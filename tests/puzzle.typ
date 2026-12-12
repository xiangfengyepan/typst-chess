#import "../src/puzzle.typ": run-puzzle, pick, decode
#import "../src/render.typ": status-text, error-text

// A hand-made puzzle: Black plays Kh8-g8, then White mates on the back rank.
#let p = (id: "test0", fen: "7k/5ppp/8/8/8/8/5PPP/RR4K1 b - - 0 30", moves: ("h8g8", "a1a8"),
  rating: 1500, themes: ("mateIn1",), index: 0)

// Before any move: the opponent's move is played, White to find the answer.
#let g = run-puzzle((), p)
#assert.eq(g.human, "white")
#assert.eq(g.plies.len(), 1)
#assert.eq(g.plies.at(0).by, "engine")
#assert.eq(g.plies.at(0).san, "Kg8")
#assert.eq(g.solved, false)
#assert(status-text(g).starts-with("Your opponent played Kg8"))

// The solution.
#let s = run-puzzle(("Ra8#",), p)
#assert(s.solved)
#assert.eq(s.status, "checkmate")
#assert(status-text(s).starts-with("Solved!"))

// Another mate is also accepted, as on Lichess.
#assert(run-puzzle(("Rb8",), p).solved)

// A legal but wrong move stops the replay before it.
#let w = run-puzzle(("h3",), p)
#assert.eq(w.error.kind, "wrong")
#assert.eq(w.error.san, "h3")
#assert.eq(w.plies.len(), 1)
#assert(not w.solved)
#assert(error-text(w).contains("is not the solution"))

// Illegal moves and moves after the solution.
#assert.eq(run-puzzle(("Ra9",), p).error.kind, "illegal")
#let o = run-puzzle(("Ra8", "h4"), p)
#assert.eq(o.error.kind, "over")
#assert(error-text(o).starts-with("The puzzle is solved"))

// A real multi-move puzzle replays its whole solution, alternating with the opponent.
#let q = pick(3, 2000, 2200)
#let tokens = q.moves.enumerate().filter(((i, _)) => calc.odd(i)).map(((_, m)) => m)
#let r = run-puzzle(tokens, q)
#assert(r.solved, message: repr(r.error))
#assert.eq(r.plies.len(), q.moves.len())
#assert.eq(r.plies.map(x => x.uci), q.moves)
