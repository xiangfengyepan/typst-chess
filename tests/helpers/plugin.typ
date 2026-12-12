// Raw plugin access for engine-level tests.
#let e = plugin.transition(plugin("../../engine.wasm").init)
#let START = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
#let apply(fen, moves, token) = json(e.apply(bytes(fen), bytes(moves), bytes(token)))
#let status(fen, moves) = json(e.status(bytes(fen), bytes(moves)))
#let think(fen, moves, depth) = json(e.think(bytes(fen), bytes(moves), bytes(repr(depth)), bytes("-1"), bytes("0")))
