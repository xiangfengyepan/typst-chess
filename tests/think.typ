// Engine smoke test: `think` returns legal best moves, reports depth and mate scores.
#let e = plugin.transition(plugin("../engine.wasm").init)
#let START = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
#let think(fen, moves, depth, skill) = json(e.think(bytes(fen), bytes(moves), bytes(str(depth)), bytes(str(skill)), bytes("0")))

#let r = think(START, "", 4, -1)
#assert(r.uci.len() >= 4, message: repr(r))
#assert.eq(r.depth, 4)

#let r2 = think("r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4", "", 4, -1)
#assert(r2.uci.len() >= 4, message: repr(r2))

#let mate = think("6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1", "", 3, -1)
#assert.eq(mate.uci, "a1a8")
#assert.eq(mate.score, (mate: 1))

// Replaying history: after 1.e4 it's Black's move; the reply must be a Black move.
#let r3 = think(START, "e2e4", 3, -1)
#assert(r3.uci.slice(1, 2) in ("7", "8"), message: repr(r3))

Engine OK.
