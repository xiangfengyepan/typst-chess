// Reference games: Stockfish's replies were recorded once (2026-12-08, engine.wasm
// built from sf_11 + engine/wasm.patch) and must never change by accident.
// If you change the engine on purpose, re-record them and note it in the changelog,
// because saved games of users would replay differently.
#import "../src/engine.typ": START
#import "../src/play.typ": run

#let engine-sans(g) = g.plies.filter(p => p.by == "engine").map(p => p.san)

#let g = run(("e4", "Nf3", "Bc4", "d3", "O-O"), "white", START, 4, none)
#assert.eq(engine-sans(g), ("d5", "dxe4", "b5", "bxc4", "cxd3"))
#assert.eq(g.error, none)

// Skill Level 5, human Black: Stockfish ends it with Scholar's mate.
#let g2 = run(("e5", "Nc6", "Bc5", "d6"), "black", START, 4, 5)
#assert.eq(engine-sans(g2), ("e4", "Nc3", "Qf3", "Bc4", "Qxf7#"))
#assert.eq(g2.status, "checkmate")

reference OK
