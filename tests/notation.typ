// Short algebraic (SAN), long algebraic (FIDE) and coordinate (UCI) moves.
#import "../src/parse.typ": normalize, tokens
#import "../src/engine.typ": START
#import "../src/play.typ": run-free

#assert.eq(normalize("e2-e4"), "e2e4")
#assert.eq(normalize("Ng1-f3"), "g1f3")
#assert.eq(normalize("e4xd5"), "e4d5")
#assert.eq(normalize("Bf1xb5+"), "f1b5")
#assert.eq(normalize("e7-e8=Q"), "e7e8q")
#assert.eq(normalize("Nf3"), "Nf3")
#assert.eq(normalize("O-O"), "O-O")
#assert.eq(normalize("e2e4"), "e2e4")

// The same opening in the three notations gives the same position.
#let short = run-free(tokens[1. e4 d5 2. exd5 Qxd5 3. Nc3], START, 4, none)
#let long = run-free(tokens[1. e2-e4 d7-d5 2. e4xd5 Qd8xd5 3. Nb1-c3], START, 4, none)
#let coord = run-free(tokens[1. e2e4 d7d5 2. e4d5 d8d5 3. b1c3], START, 4, none)
#assert.eq(short.fen, long.fen)
#assert.eq(short.fen, coord.fen)
#assert.eq(long.plies.map(p => p.san), ("e4", "d5", "exd5", "Qxd5", "Nc3"))

// FIDE Laws of Chess, Appendix C forms: 0-0, exd6 e.p., d8Q, ++, (=).
#let castle = run-free(tokens[1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. 0-0 (=) Nf6], START, 4, none)
#assert.eq(castle.error, none)
#assert.eq(castle.plies.at(6).san, "O-O")
#let ep = run-free(tokens[1. e4 a6 2. e5 d5 3. exd6 e.p.], START, 4, none)
#assert.eq(ep.error, none)
#assert.eq(ep.plies.last().san, "exd6")
#let promo = run-free(tokens[1. d8Q], "8/3P4/8/8/8/8/k7/4K3 w - - 0 1", 4, none)
#assert.eq(promo.error, none)
#assert.eq(promo.plies.last().san, "d8=Q")
#let mate = run-free(tokens[1. e4 e5 2. Qh5 Nc6 3. Bc4 Nf6 4. Qxf7++], START, 4, none)
#assert.eq(mate.status, "checkmate")
