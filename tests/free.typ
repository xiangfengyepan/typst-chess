// Free play: both sides typed, checked for legality, no engine replies.
#import "../src/engine.typ": START
#import "../src/play.typ": run-free
#import "../lib.typ": game

#let g = run-free(("e4", "e5", "Qh5", "Nc6", "Bc4", "Nf6", "Qxf7#"), START, 4, none)
#assert.eq(g.plies.len(), 7)
#assert.eq(g.status, "checkmate")
#assert.eq(g.turn, "b")
#assert(g.plies.all(p => p.by == "human"))
#assert.eq(g.score, (mate: 1))
#assert.eq(g.error, none)

#let bad = run-free(("e4", "e4"), START, 4, none)
#assert.eq(bad.error.kind, "illegal")
#assert.eq(bad.error.index, 1)

#let analysed = run-free(("e4", "e5"), START, 4, none, analyse: true)
#assert(analysed.score != none)

#show: game.with(mode: "free", eval-bar: true, depth: 4, board: "ice")
1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7\#
