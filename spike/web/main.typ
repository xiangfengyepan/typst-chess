// checkmate-me web-editor timing test.
// Upload this file and engine.wasm (from the repo root) to a new typst.app project.
// Change `depth` below (4, 6, 8, 10, 12) and note how long the preview takes to update.
#let depth = 6

#let e = plugin.transition(plugin("engine.wasm").init)
#let fen = "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1"
#let r = json(e.think(bytes(fen), bytes(""), bytes(str(depth)), bytes("-1"), bytes("0")))

= Stockfish 11 in the web editor
Depth #depth: best move *#r.uci*, score #repr(r.score).

// Edit this number after each run to force a fresh search: #depth
