// Puzzle mode: Lichess puzzles (CC0) from data/puzzles.bin, chosen by seed and rating.
// The record layout is documented in data/build.py.
#import "engine.typ": apply, status

#let _data = read("../data/puzzles.bin", encoding: none)
#let _size = 57
#let count = calc.quo(_data.len(), _size)
#let _plies-max = 10
#let _alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
#let _files = "abcdefgh"
#let _letters = (none, "P", "N", "B", "R", "Q", "K", none, none, "p", "n", "b", "r", "q", "k")
// Same order as THEMES in data/build.py.
#let _themes = (
  "mate", "mateIn1", "mateIn2", "mateIn3", "mateIn4", "mateIn5", "fork", "pin",
  "skewer", "sacrifice", "discoveredAttack", "doubleCheck", "deflection", "attraction",
  "clearance", "interference", "intermezzo", "xRayAttack", "hangingPiece", "trappedPiece",
  "capturingDefender", "quietMove", "defensiveMove", "zugzwang", "promotion",
  "backRankMate", "smotheredMate", "kingsideAttack", "exposedKing", "opening",
  "middlegame", "endgame",
)
// Display names, as Lichess writes them.
#let _theme-names = (
  mate: "Checkmate", mateIn1: "Mate in 1", mateIn2: "Mate in 2", mateIn3: "Mate in 3",
  mateIn4: "Mate in 4", mateIn5: "Mate in 5", fork: "Fork", pin: "Pin", skewer: "Skewer",
  sacrifice: "Sacrifice", discoveredAttack: "Discovered attack", doubleCheck: "Double check",
  deflection: "Deflection", attraction: "Attraction", clearance: "Clearance",
  interference: "Interference", intermezzo: "Intermezzo", xRayAttack: "X-ray attack",
  hangingPiece: "Hanging piece", trappedPiece: "Trapped piece",
  capturingDefender: "Capture the defender", quietMove: "Quiet move",
  defensiveMove: "Defensive move", zugzwang: "Zugzwang", promotion: "Promotion",
  backRankMate: "Back rank mate", smotheredMate: "Smothered mate",
  kingsideAttack: "Kingside attack", exposedKing: "Exposed king", opening: "Opening",
  middlegame: "Middlegame", endgame: "Endgame",
)

#let _u(off, n) = int.from-bytes(_data.slice(off, off + n), endian: "big", signed: false)
#let _rating-at(i) = _u(i * _size + 47, 2)

/// Lowest and highest rating in the puzzle set.
#let min-rating = _rating-at(0)
#let max-rating = _rating-at(count - 1)

/// First puzzle index whose rating is at least `r`.
#let _lower-bound(r) = {
  let (lo, hi) = (0, count)
  while lo < hi {
    let mid = calc.quo(lo + hi, 2)
    if _rating-at(mid) < r { lo = mid + 1 } else { hi = mid }
  }
  lo
}

#let _square(n) = _files.at(calc.rem(n, 8)) + str(calc.quo(n, 8) + 1)

#let _move(w) = {
  let promo = calc.rem(w, 8)
  _square(calc.quo(w, 512)) + _square(calc.rem(calc.quo(w, 8), 64)) + ("", "n", "b", "r", "q").at(promo)
}

/// Decodes puzzle `i`: (index, id, fen, moves (UCI, the opponent's first), rating, themes).
#let decode(i) = {
  let base = i * _size
  let rec = _data.slice(base, base + _size)
  let occupied = ()
  for k in range(8) {
    let b = rec.at(k)
    for j in range(8) { occupied.push(calc.rem(calc.quo(b, calc.pow(2, 7 - j)), 2) == 1) }
  }
  let nibbles = ()
  for k in range(16) {
    let b = rec.at(8 + k)
    nibbles.push(calc.quo(b, 16))
    nibbles.push(calc.rem(b, 16))
  }
  let rows = ()
  let next = 0
  for r in range(8) {
    let row = ""
    let empty = 0
    for f in range(8) {
      if occupied.at(r * 8 + f) {
        if empty > 0 { row += str(empty); empty = 0 }
        row += _letters.at(nibbles.at(next))
        next += 1
      } else { empty += 1 }
    }
    if empty > 0 { row += str(empty) }
    rows.push(row)
  }
  let flags = rec.at(24)
  let black = calc.rem(flags, 2) == 1
  let castling = range(4).filter(k => calc.rem(calc.quo(flags, calc.pow(2, k + 1)), 2) == 1)
    .map(k => "KQkq".at(k)).join()
  let ep-file = calc.quo(rec.at(25), 16)
  let ep = if ep-file == 0 { "-" } else { _files.at(ep-file - 1) + if black { "3" } else { "6" } }
  let n = calc.rem(rec.at(25), 16)
  let fen = (
    rows.join("/"),
    if black { "b" } else { "w" },
    if castling == none { "-" } else { castling },
    ep,
    "0",
    str(calc.max(1, rec.at(26))),
  ).join(" ")
  let moves = range(n).map(k => _move(_u(base + 27 + 2 * k, 2)))
  let pid = _u(base + 49, 4)
  let id = ""
  for _ in range(5) {
    id = _alphabet.at(calc.rem(pid, 62)) + id
    pid = calc.quo(pid, 62)
  }
  let bits = _u(base + 53, 4)
  let themes = range(_themes.len()).filter(k => calc.rem(calc.quo(bits, calc.pow(2, k)), 2) == 1)
    .map(k => _themes.at(k))
  (index: i, id: id, fen: fen, moves: moves, rating: _u(base + 47, 2), themes: themes)
}

/// Display name of a Lichess theme key.
#let theme-name(t) = _theme-names.at(t, default: t)

/// A well-spread index in 0..n from any integer seed (Park–Miller, no overflow).
#let _spread(seed, n) = {
  let m = 2147483647
  let s = calc.rem-euclid(seed, m - 1) + 1
  for _ in range(4) { s = calc.rem(s * 48271, m) }
  calc.rem(s, n)
}

/// (lo, hi) rating bounds from the `rating` parameter: auto, an integer, or (min, max).
#let rating-range(rating) = {
  if rating == auto { (min-rating, max-rating) } else if type(rating) == int { (rating - 100, rating + 100) } else { rating }
}

/// The puzzle for `seed` within the rating range (lo, hi), both inclusive.
#let pick(seed, lo, hi) = {
  let a = _lower-bound(lo)
  let b = _lower-bound(hi + 1)
  assert(b > a, message: "no puzzle rated " + str(lo) + "–" + str(hi) + "; the puzzles are rated "
    + str(min-rating) + "–" + str(max-rating))
  decode(a + _spread(seed, b - a))
}

/// Plays a puzzle. `tokens`: the solver's moves. The opponent's first move is played
/// for you; after each correct move the opponent's reply follows. A wrong move stops
/// the replay with error kind "wrong" (the board stays before it). Any mating move
/// counts as correct, as on Lichess.
/// Returns the game dictionary of play.typ plus (puzzle, solved).
#let run-puzzle(tokens, p) = {
  let fen = p.fen
  let sol = p.moves
  let first = apply(fen, (), sol.at(0))
  let moves = (first.uci,)
  let plies = ((san: first.san, uci: first.uci, fen: first.fen, by: "engine", score: none),)
  let human = if first.fen.split(" ").at(1) == "w" { "white" } else { "black" }
  let state = (fen: first.fen, status: first.status)
  let k = 1
  let error = none
  for (i, tok) in tokens.enumerate() {
    let last = i == tokens.len() - 1
    if k >= sol.len() {
      error = (kind: "over", token: tok, index: i, last: last, legal: ())
      break
    }
    let r = apply(fen, moves, tok)
    if not r.ok {
      error = (kind: "illegal", token: tok, index: i, last: last, legal: r.at("legal", default: ()))
      break
    }
    if r.uci != sol.at(k) and r.status != "checkmate" {
      error = (kind: "wrong", token: tok, san: r.san, index: i, last: last, legal: ())
      break
    }
    moves.push(r.uci)
    plies.push((san: r.san, uci: r.uci, fen: r.fen, by: "human", score: none))
    state = (fen: r.fen, status: r.status)
    k = if r.status == "checkmate" { sol.len() } else { k + 1 }
    if k < sol.len() {
      let o = apply(fen, moves, sol.at(k))
      moves.push(o.uci)
      plies.push((san: o.san, uci: o.uci, fen: o.fen, by: "engine", score: none))
      state = (fen: o.fen, status: o.status)
      k += 1
    }
  }
  (
    start: fen,
    human: human,
    free: false,
    puzzle: p,
    solved: k >= sol.len(),
    plies: plies,
    fen: state.fen,
    turn: state.fen.split(" ").at(1),
    status: state.status,
    score: none,
    error: error,
  )
}
