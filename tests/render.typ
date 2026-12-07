#import "../src/themes.typ": theme
#import "../src/render.typ": board, scoresheet, eval-bar, status-line, status-text, error-text, parse-fen, king-square
#import "../src/engine.typ": START

#set page(width: auto, height: auto, margin: 5mm)

// Themes.
#assert.eq(theme("print").border, rgb("#151816"))
#assert.eq(theme((dark: red)).dark, red)
#assert.eq(theme((dark: red)).light, white)
#assert.eq(theme("walnut").light, rgb("#ecd3a8"))
#for name in ("print", "walnut", "tournament", "ice") { assert(type(theme(name)) == dictionary) }

// FEN helpers.
#let sq = parse-fen(START)
#assert.eq(sq.at("e1"), "K")
#assert.eq(sq.at("d8"), "q")
#assert.eq(sq.at("e4", default: none), none)
#assert.eq(king-square(START, "w"), "e1")
#assert.eq(king-square(START, "b"), "e8")

// Status wording.
#let base = (start: START, human: "white", fen: START, turn: "w", status: "ongoing", score: none, error: none)
#let ply(san, by) = (san: san, uci: "", fen: START, by: by, score: none)
#assert.eq(status-text(base + (plies: ())), "Your move.")
#assert.eq(status-text(base + (plies: (ply("e4", "human"), ply("e5", "engine")))), "Stockfish played e5. Your move.")
#assert.eq(status-text(base + (status: "check", plies: (ply("e4", "human"), ply("Qh4+", "engine")))), "Stockfish played Qh4+. Your move. Check.")
#assert.eq(status-text(base + (status: "checkmate", turn: "w", plies: ())), "Checkmate. Stockfish wins.")
#assert.eq(status-text(base + (status: "checkmate", turn: "b", plies: ())), "Checkmate. You win.")
#assert.eq(status-text(base + (status: "stalemate", plies: ())), "Stalemate. Draw.")
#assert.eq(status-text(base + (status: "draw-50", plies: ())), "Draw by the fifty-move rule.")
#assert.eq(status-text(base + (status: "draw-repetition", plies: ())), "Draw by threefold repetition.")
#assert.eq(status-text(base + (status: "draw-material", plies: ())), "Draw by insufficient material.")

#assert.eq(error-text(base + (plies: ())), none)
#assert.eq(
  error-text(base + (plies: (), error: (kind: "illegal", token: "Ke3", index: 1, last: true, legal: ("e4", "d4")))),
  "Illegal move “Ke3” (your move 2). Legal moves: e4, d4.",
)
#assert(error-text(base + (plies: (), error: (kind: "illegal", token: "Ke3", index: 1, last: false, legal: ("e4",)))).ends-with("Stockfish's earlier replies may differ."))
#assert.eq(
  error-text(base + (plies: (), error: (kind: "over", token: "h6", index: 3, last: false, legal: ()))),
  "The game is over; “h6” and later moves were ignored.",
)

// Every theme renders, both orientations, with highlights.
#for name in ("print", "walnut", "tournament", "ice") {
  for flip in (false, true) {
    board(START, style: theme(name), flip: flip, last: ("e2", "e4"), check: "e1", size: 6cm)
  }
}
#board(START, style: theme("print"), coordinates: false, size: 4cm)

#let g = base + (plies: (ply("e4", "human"), ply("e5", "engine"), ply("Nf3", "human")))
#scoresheet(g)
#eval-bar((cp: 34), 5cm)
#eval-bar((mate: -2), 5cm)
#eval-bar(none, 5cm)
#status-line(g)
