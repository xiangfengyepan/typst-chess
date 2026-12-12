// checkmate-me — Typst plugin wrapper around Stockfish 11.
// Copyright (C) 2026 checkmate-me contributors. GPL-3.0-or-later (same as Stockfish).
//
// Typst plugin protocol (wasm-minimal-protocol): every exported function takes the
// lengths of its byte arguments, fetches them with write_args_to_buffer, and hands
// back one byte result with send_result_to_host. Return 0 = ok, 1 = error (the
// result bytes are then the error message).
//
// All arguments are plain UTF-8 strings. All successful results are JSON.

#include <algorithm>
#include <cctype>
#include <cstdint>
#include <cstdlib>
#include <deque>
#include <iostream>
#include <memory>
#include <sstream>
#include <streambuf>
#include <string>
#include <vector>

#include "Stockfish/src/bitboard.h"
#include "Stockfish/src/endgame.h"
#include "Stockfish/src/movegen.h"
#include "Stockfish/src/position.h"
#include "Stockfish/src/search.h"
#include "Stockfish/src/thread.h"
#include "Stockfish/src/tt.h"
#include "Stockfish/src/uci.h"

namespace PSQT { void init(); }

// Seed for the Skill Level move choice (declared in the patched misc.h). 0 = default.
uint64_t TypstSkillSeed = 0;

extern "C" {
__attribute__((import_module("typst_env"), import_name("wasm_minimal_protocol_send_result_to_host")))
void wasm_minimal_protocol_send_result_to_host(const uint8_t* ptr, size_t len);
__attribute__((import_module("typst_env"), import_name("wasm_minimal_protocol_write_args_to_buffer")))
void wasm_minimal_protocol_write_args_to_buffer(uint8_t* ptr);
void _initialize(void); // static constructors (wasi reactor)
}

namespace {

std::string result_buf;

int32_t ok(const std::string& s) {
  result_buf = s;
  wasm_minimal_protocol_send_result_to_host(
      reinterpret_cast<const uint8_t*>(result_buf.data()), result_buf.size());
  return 0;
}

int32_t fail(const std::string& s) {
  ok(s);
  return 1;
}

std::vector<std::string> read_args(std::initializer_list<size_t> lens) {
  size_t total = 0;
  for (size_t l : lens) total += l;
  std::vector<uint8_t> buf(total + 1);
  wasm_minimal_protocol_write_args_to_buffer(buf.data());
  std::vector<std::string> out;
  size_t off = 0;
  for (size_t l : lens) {
    out.emplace_back(reinterpret_cast<const char*>(buf.data()) + off, l);
    off += l;
  }
  return out;
}

// Discards everything Stockfish prints (info lines, bestmove).
struct NullBuf : std::streambuf {
  int overflow(int c) override { return c; }
} nullbuf;

std::string json_str(const std::string& s) {
  std::string o = "\"";
  for (char c : s) {
    if (c == '"' || c == '\\') o += '\\';
    o += c;
  }
  return o + "\"";
}

// Checks the parts of a FEN that Stockfish's Position::set() trusts blindly.
// Returns an empty string when the FEN is usable, else the reason.
bool all_digits(const std::string& s) {
  return !s.empty() && std::all_of(s.begin(), s.end(), [](char c) { return c >= '0' && c <= '9'; });
}

std::string fen_problem(const std::string& fen) {
  std::istringstream is(fen);
  std::string board, side, castling, ep, half, full;
  if (!(is >> board)) return "empty";
  is >> side >> castling >> ep >> half >> full;

  char sq[64]; // sq[row * 8 + file], row 0 = rank 8
  std::fill(sq, sq + 64, '.');
  int rank = 0, file = 0, wk = 0, bk = 0, white = 0, black = 0, wp = 0, bp = 0;
  for (char c : board) {
    if (c == '/') {
      if (file != 8) return "rank " + std::to_string(8 - rank) + " does not have 8 squares";
      if (++rank > 7) return "more than 8 ranks";
      file = 0;
    } else if (c >= '1' && c <= '8') {
      file += c - '0';
    } else if (std::string("pnbrqkPNBRQK").find(c) != std::string::npos) {
      if ((c == 'p' || c == 'P') && (rank == 0 || rank == 7)) return "pawn on the first or last rank";
      if (file > 7) return "rank " + std::to_string(8 - rank) + " has more than 8 squares";
      sq[rank * 8 + file] = c;
      wk += c == 'K', bk += c == 'k', wp += c == 'P', bp += c == 'p';
      (std::isupper(static_cast<unsigned char>(c)) ? white : black) += 1;
      ++file;
    } else if (static_cast<unsigned char>(c) >= 0x80) {
      return "unexpected character in the piece placement";
    } else {
      return std::string("unexpected character '") + c + "'";
    }
    if (file > 8) return "rank " + std::to_string(8 - rank) + " has more than 8 squares";
  }
  if (rank != 7 || file != 8) return "expected 8 ranks of 8 squares";
  if (wk != 1 || bk != 1) return "each side needs exactly one king";
  if (white > 16 || black > 16) return "too many pieces (at most 16 per side)";
  if (wp > 8 || bp > 8) return "too many pawns (at most 8 per side)";
  if (side != "w" && side != "b") return "side to move must be w or b";

  if (!castling.empty() && castling != "-") {
    std::string seen;
    for (char c : castling) {
      if (std::string("KQkq").find(c) == std::string::npos || seen.find(c) != std::string::npos)
        return "castling field must be - or a combination of K, Q, k, q";
      seen += c;
      bool w = c == 'K' || c == 'Q';
      int row = w ? 7 : 0, rook_file = (c == 'K' || c == 'k') ? 7 : 0;
      if (sq[row * 8 + 4] != (w ? 'K' : 'k') || sq[row * 8 + rook_file] != (w ? 'R' : 'r'))
        return std::string("castling right ") + c + " needs the king on " + (w ? "e1" : "e8")
               + " and a rook on " + char('a' + rook_file) + (w ? "1" : "8");
    }
  }
  if (!ep.empty() && ep != "-"
      && !(ep.size() == 2 && ep[0] >= 'a' && ep[0] <= 'h' && (ep[1] == '3' || ep[1] == '6')))
    return "en passant square must be - or a square on rank 3 or 6";
  if ((!half.empty() && !all_digits(half)) || (!full.empty() && !all_digits(full)))
    return "move counters must be numbers";
  return "";
}

// A position replayed from a FEN plus space-separated UCI moves.
struct Game {
  Position pos;
  StateListPtr states{new std::deque<StateInfo>(1)};
  std::vector<Key> keys;   // position keys, start position first
  std::string fen_error;   // invalid start FEN (author error)
  int bad_at = -1;         // index of the first illegal history move

  Game(const std::string& fen, const std::string& moves) {
    fen_error = fen_problem(fen);
    if (!fen_error.empty()) return;
    pos.set(fen, false, &states->back(), Threads.main());
    Color them = ~pos.side_to_move();
    if (pos.attackers_to(pos.square<KING>(them)) & pos.pieces(pos.side_to_move())) {
      fen_error = "the side not to move is in check";
      return;
    }
    keys.push_back(pos.key());
    std::istringstream is(moves);
    std::string tok;
    int i = 0;
    while (is >> tok) {
      Move m = UCI::to_move(pos, tok);
      if (m == MOVE_NONE) {
        bad_at = i;
        return;
      }
      states->emplace_back();
      pos.do_move(m, states->back());
      keys.push_back(pos.key());
      ++i;
    }
  }
};

bool insufficient_material(const Position& pos) {
  if (pos.pieces(PAWN) || pos.pieces(ROOK) || pos.pieces(QUEEN)) return false;
  int minors = popcount(pos.pieces(KNIGHT) | pos.pieces(BISHOP));
  if (minors <= 1) return true;
  // K+B v K+B with both bishops on the same colour.
  if (!pos.pieces(KNIGHT) && pos.count<BISHOP>(WHITE) == 1 && pos.count<BISHOP>(BLACK) == 1) {
    Bitboard b = pos.pieces(BISHOP);
    return !(b & DarkSquares) || !(b & ~DarkSquares);
  }
  return false;
}

// `keys` holds every earlier position key; the current one is pos.key().
std::string game_status(Position& pos, const std::vector<Key>& keys) {
  if (MoveList<LEGAL>(pos).size() == 0) return pos.checkers() ? "checkmate" : "stalemate";
  if (pos.rule50_count() >= 100) return "draw-50";
  int seen = 0;
  for (Key k : keys) seen += k == pos.key();
  if (seen >= 2) return "draw-repetition";
  if (insufficient_material(pos)) return "draw-material";
  return pos.checkers() ? "check" : "ongoing";
}

std::string game_status(Game& g) {
  std::vector<Key> earlier(g.keys.begin(), g.keys.end() - 1);
  return game_status(g.pos, earlier);
}

// Standard algebraic notation of a legal move, with +/# suffix.
std::string to_san(Position& pos, Move m) {
  Square from = from_sq(m), to = to_sq(m);
  std::string s;
  if (type_of(m) == CASTLING) {
    s = to > from ? "O-O" : "O-O-O";
  } else {
    PieceType pt = type_of(pos.moved_piece(m));
    bool capture = pos.capture(m);
    if (pt == PAWN) {
      if (capture) s += char('a' + file_of(from));
    } else {
      s += " PNBRQK"[pt];
      bool same_file = false, same_rank = false, ambiguous = false;
      for (const auto& other : MoveList<LEGAL>(pos)) {
        Move o = other;
        if (o == m || to_sq(o) != to || type_of(o) == CASTLING) continue;
        if (type_of(pos.moved_piece(o)) != pt) continue;
        ambiguous = true;
        same_file |= file_of(from_sq(o)) == file_of(from);
        same_rank |= rank_of(from_sq(o)) == rank_of(from);
      }
      if (ambiguous) {
        if (!same_file) s += char('a' + file_of(from));
        else if (!same_rank) s += char('1' + rank_of(from));
        else s += UCI::square(from);
      }
    }
    if (capture) s += 'x';
    s += UCI::square(to);
    if (type_of(m) == PROMOTION) s += std::string("=") + " PNBRQK"[promotion_type(m)];
  }
  StateInfo st;
  pos.do_move(m, st);
  if (pos.checkers()) s += MoveList<LEGAL>(pos).size() == 0 ? "#" : "+";
  pos.undo_move(m);
  return s;
}

// Canonical form used to compare a typed token with a legal move's SAN:
// no check/annotation suffix, no '=', castling with letter O, promotion piece uppercase.
std::string canonical(std::string t) {
  while (!t.empty() && std::string("+#!?").find(t.back()) != std::string::npos) t.pop_back();
  bool castle = !t.empty();
  for (char c : t) castle &= c == '0' || c == 'O' || c == 'o' || c == '-';
  if (castle) {
    for (char& c : t) if (c != '-') c = 'O';
    return t;
  }
  t.erase(std::remove(t.begin(), t.end(), '='), t.end());
  size_t n = t.size();
  if (n >= 3 && t[n - 2] >= '1' && t[n - 2] <= '8' && std::string("qrbn").find(t[n - 1]) != std::string::npos)
    t[n - 1] = char(std::toupper(t[n - 1]));
  return t;
}

bool is_uci(const std::string& t) {
  if (t.size() != 4 && t.size() != 5) return false;
  if (t[0] < 'a' || t[0] > 'h' || t[1] < '1' || t[1] > '8') return false;
  if (t[2] < 'a' || t[2] > 'h' || t[3] < '1' || t[3] > '8') return false;
  return t.size() == 4 || std::string("qrbnQRBN").find(t[4]) != std::string::npos;
}

// The legal move a token names (SAN or UCI), or MOVE_NONE.
Move parse_token(Position& pos, const std::string& token) {
  std::string t = token;
  while (!t.empty() && std::string("+#!?").find(t.back()) != std::string::npos) t.pop_back();
  if (is_uci(t)) {
    if (t.size() == 5) t[4] = char(std::tolower(t[4]));
    Move m = UCI::to_move(pos, t);
    if (m != MOVE_NONE) return m;
  }
  std::string want = canonical(token);
  for (const auto& lm : MoveList<LEGAL>(pos))
    if (canonical(to_san(pos, lm)) == want) return lm;
  return MOVE_NONE;
}

std::string legal_san_list(Position& pos) {
  std::string o = "[";
  bool first = true;
  for (const auto& lm : MoveList<LEGAL>(pos)) {
    o += (first ? "" : ",") + json_str(to_san(pos, lm));
    first = false;
  }
  return o + "]";
}

// Score from White's point of view, as {"cp":n} or {"mate":n}.
std::string score_json(Value v, Color us) {
  std::ostringstream o;
  if (std::abs(v) >= VALUE_MATE_IN_MAX_PLY) {
    int mate = (v > 0 ? VALUE_MATE - v + 1 : -VALUE_MATE - v) / 2;
    o << "{\"mate\":" << (us == WHITE ? mate : -mate) << "}";
  } else {
    int cp = v * 100 / PawnValueEg;
    o << "{\"cp\":" << (us == WHITE ? cp : -cp) << "}";
  }
  return o.str();
}

bool parse_int(std::string s, int& out) {
  // Typst's str() writes negative numbers with U+2212 MINUS SIGN.
  if (s.compare(0, 3, "\xE2\x88\x92") == 0) s = "-" + s.substr(3);
  if (s.empty()) return false;
  char* end = nullptr;
  long v = std::strtol(s.c_str(), &end, 10);
  if (*end != '\0') return false;
  out = int(v);
  return true;
}

// A Typst integer (repr), possibly with U+2212 MINUS SIGN.
bool parse_i64(std::string s, long long& out) {
  if (s.compare(0, 3, "\xE2\x88\x92") == 0) s = "-" + s.substr(3);
  if (s.empty()) return false;
  char* end = nullptr;
  long long v = std::strtoll(s.c_str(), &end, 10);
  if (*end != '\0') return false;
  out = v;
  return true;
}

} // namespace

extern "C" {

// Called once through `plugin.transition(p.init)`.
__attribute__((export_name("init"))) int32_t init() {
  _initialize();
  std::cout.rdbuf(&nullbuf);
  std::cerr.rdbuf(&nullbuf);
  UCI::init(Options);
  PSQT::init();
  Bitboards::init();
  Position::init();
  Bitbases::init();
  Endgames::init();
  Options["Hash"] = std::string("1");
  Threads.set(1);
  Search::clear();
  return ok("");
}

// think(fen, moves, depth, skill, seed): Stockfish's best move after `moves`.
// `seed` only changes which move a reduced Skill Level picks; 0 keeps the old choice.
__attribute__((export_name("think"))) int32_t think(size_t a, size_t b, size_t c, size_t d, size_t e) {
  auto args = read_args({a, b, c, d, e});
  int depth = 0, skill = 0;
  long long seed = 0;
  if (!parse_int(args[2], depth) || depth < 1 || depth > 20)
    return fail("depth must be an integer from 1 to 20, got " + args[2]);
  if (!parse_int(args[3], skill) || skill < -1 || skill > 20)
    return fail("skill must be -1 (none) or 0..20, got " + args[3]);
  if (!parse_i64(args[4], seed)) return fail("seed must be an integer, got " + args[4]);
  TypstSkillSeed = uint64_t(seed);

  Game g(args[0], args[1]);
  if (!g.fen_error.empty()) return fail("invalid fen: " + g.fen_error);
  if (g.bad_at >= 0) return fail("illegal move in history at index " + std::to_string(g.bad_at));
  if (MoveList<LEGAL>(g.pos).size() == 0) return fail("think: no legal moves, the game is over");

  Color us = g.pos.side_to_move();
  std::vector<Key> keys = g.keys; // positions up to and including the root
  Search::clear();
  Options["Skill Level"] = std::to_string(skill < 0 ? 20 : skill);

  Search::LimitsType limits;
  limits.startTime = now();
  limits.depth = depth;
  Threads.start_thinking(g.pos, g.states, limits); // synchronous under wasi

  const Search::RootMoves& rms = Threads.main()->rootMoves;
  const Search::RootMove& rm = rms[0];
  Move best = rm.pv[0];
  std::string uci = UCI::move(best, false);
  // With a skill level, rootMoves[0] is the move Stockfish chose to play, whose score
  // may be -VALUE_INFINITE (it dropped out of the searched lines). Report the
  // engine's evaluation of the position instead: the best real score.
  Value eval = -VALUE_INFINITE;
  for (const auto& r : rms)
    if (r.score != -VALUE_INFINITE) eval = std::max(eval, r.score);
  if (eval == -VALUE_INFINITE) eval = rm.previousScore != -VALUE_INFINITE ? rm.previousScore : VALUE_ZERO;
  std::string score = score_json(eval, us);

  // Position after the reply, from the thread's root position.
  Position& root = Threads.main()->rootPos;
  std::string san = to_san(root, best);
  StateInfo st;
  root.do_move(best, st);
  std::string fen = root.fen();
  std::string status = game_status(root, keys);
  root.undo_move(best);

  std::ostringstream o;
  o << "{\"uci\":" << json_str(uci) << ",\"san\":" << json_str(san) << ",\"fen\":" << json_str(fen)
    << ",\"status\":" << json_str(status) << ",\"score\":" << score
    << ",\"depth\":" << depth << "}";
  return ok(o.str());
}

// apply(fen, moves, token): play the human's move `token` (SAN or UCI) after `moves`.
__attribute__((export_name("apply"))) int32_t apply(size_t a, size_t b, size_t c) {
  auto args = read_args({a, b, c});
  Game g(args[0], args[1]);
  if (!g.fen_error.empty()) return fail("invalid fen: " + g.fen_error);
  if (g.bad_at >= 0)
    return ok("{\"ok\":false,\"error\":\"bad-history\",\"at\":" + std::to_string(g.bad_at) + "}");

  Move m = parse_token(g.pos, args[2]);
  if (m == MOVE_NONE)
    return ok("{\"ok\":false,\"error\":\"illegal\",\"legal\":" + legal_san_list(g.pos) + "}");

  std::string san = to_san(g.pos, m);
  std::string uci = UCI::move(m, false);
  g.states->emplace_back();
  g.pos.do_move(m, g.states->back());
  g.keys.push_back(g.pos.key());

  std::ostringstream o;
  o << "{\"ok\":true,\"uci\":" << json_str(uci) << ",\"san\":" << json_str(san)
    << ",\"fen\":" << json_str(g.pos.fen()) << ",\"status\":" << json_str(game_status(g)) << "}";
  return ok(o.str());
}

// status(fen, moves): the position after `moves` and whether the game is over.
__attribute__((export_name("status"))) int32_t status(size_t a, size_t b) {
  auto args = read_args({a, b});
  Game g(args[0], args[1]);
  if (!g.fen_error.empty()) return fail("invalid fen: " + g.fen_error);
  if (g.bad_at >= 0) return fail("illegal move in history at index " + std::to_string(g.bad_at));
  std::ostringstream o;
  o << "{\"fen\":" << json_str(g.pos.fen()) << ",\"turn\":\""
    << (g.pos.side_to_move() == WHITE ? "w" : "b") << "\",\"status\":" << json_str(game_status(g)) << "}";
  return ok(o.str());
}

} // extern "C"
