#import "../src/engine.typ": START
#import "../src/play.typ": run, pick-side

// Human White plays e4; Stockfish answers.
#let g = run(("e4",), "white", START, 2, none)
#assert.eq(g.plies.len(), 2)
#assert.eq(g.plies.at(0).by, "human")
#assert.eq(g.plies.at(0).san, "e4")
#assert.eq(g.plies.at(1).by, "engine")
#assert.eq(g.turn, "w")
#assert.eq(g.error, none)
#assert.eq(g.status, "ongoing")
#assert(g.score != none)
#assert.eq(g.fen, g.plies.at(1).fen)

// Human Black: Stockfish opens.
#let b = run((), "black", START, 2, none)
#assert.eq(b.plies.len(), 1)
#assert.eq(b.plies.at(0).by, "engine")
#assert.eq(b.turn, "b")

// Illegal move stops the game at that token.
#let bad = run(("e4", "Ke3"), "white", START, 2, none)
#assert.eq(bad.error.kind, "illegal")
#assert.eq(bad.error.token, "Ke3")
#assert.eq(bad.error.index, 1)
#assert.eq(bad.error.last, true)
#assert(bad.error.legal.len() > 0)
#assert.eq(bad.plies.len(), 2)

// Moves after mate are reported, not played.
#let m = run(("Ra8#", "h6", "h5"), "white", "6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1", 2, none)
#assert.eq(m.status, "checkmate")
#assert.eq(m.plies.len(), 1)
#assert.eq(m.error.kind, "over")
#assert.eq(m.error.token, "h6")
#assert.eq(m.error.index, 1)

// Custom FEN with Black to move and a White human: Stockfish moves first.
#let c = run((), "white", "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1", 2, none)
#assert.eq(c.plies.len(), 1)
#assert.eq(c.plies.at(0).by, "engine")
#assert.eq(c.turn, "w")

// Engine mates the human: the game ends after Stockfish's move.
#let lost = run(("Kh1",), "white", "6k1/8/8/8/8/8/r7/6K1 w - - 0 1", 3, none)
#assert.eq(lost.error, none)
#assert(lost.plies.len() == 2)

#assert.eq(pick-side("white", 0), "white")
#assert.eq(pick-side("black", 0), "black")
#assert.eq(pick-side("random", 0), "white")
#assert.eq(pick-side("random", 1), "black")

play OK
