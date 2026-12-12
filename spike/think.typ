// Spike: one Stockfish search. Inputs: --input depth=N --input fen="<fen>"
#let e = plugin.transition(plugin("../engine.wasm").init)
#let depth = sys.inputs.at("depth", default: "6")
#let fen = sys.inputs.at("fen", default: "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1")
#let r = json(e.think(bytes(fen), bytes(""), bytes(depth), bytes("-1"), bytes("0")))
#r.uci #repr(r.score) depth #r.depth
