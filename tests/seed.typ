#import "../lib.typ": game
#import "../src/play.typ": run
#import "../src/engine.typ": START

// The seed only changes moves picked at a reduced skill level, and seed 0 is the default.
#let full = range(4).map(s => run(("e4",), "white", START, 4, none, seed: s).plies.at(1).uci)
#assert(full.all(m => m == full.at(0)))
#let weak = range(8).map(s => run((), "black", START, 4, 0, seed: s).plies.at(0).uci)
#assert(weak.dedup().len() > 1, message: repr(weak))
#assert.eq(run((), "black", START, 4, 0).plies, run((), "black", START, 4, 0, seed: 0).plies)

// Every way of giving a seed compiles; puzzle mode works with a date and a rating.
#show: game.with(mode: "puzzle", seed: datetime(year: 2026, month: 1, day: 1), rating: (1900, 2000), positions: false)
