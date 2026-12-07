#import "helpers/plugin.typ": apply, START

#let san(fen, moves, token) = {
  let r = apply(fen, moves, token)
  assert(r.ok, message: token + ": " + repr(r))
  r.san
}

// SAN and UCI from the start position.
#assert.eq(san(START, "", "e4"), "e4")
#assert.eq(san(START, "", "e2e4"), "e4")
#assert.eq(san(START, "", "Nf3"), "Nf3")
#assert.eq(san(START, "", "g1f3"), "Nf3")
#let r = apply(START, "", "e4")
#assert.eq(r.uci, "e2e4")
#assert.eq(r.fen, "rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1")
#assert.eq(r.status, "ongoing")

// Illegal move lists the legal ones in SAN.
#let bad = apply(START, "", "Ke2")
#assert.eq(bad.ok, false)
#assert.eq(bad.error, "illegal")
#assert("e4" in bad.legal)
#assert("Nf3" in bad.legal)
#assert.eq(bad.legal.len(), 20)
#assert.eq(apply(START, "", "hello").ok, false)

// Castling spellings.
#let C = "r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1"
#for t in ("O-O", "0-0", "o-o", "e1g1", "O-O+") { assert.eq(san(C, "", t), "O-O") }
#for t in ("O-O-O", "0-0-0", "e1c1") { assert.eq(san(C, "", t), "O-O-O") }

// Promotion spellings.
#let P = "8/4P3/8/8/8/8/k7/4K3 w - - 0 1"
#for t in ("e8=Q", "e8Q", "e7e8q", "e8=q") { assert.eq(san(P, "", t), "e8=Q") }
#assert.eq(san(P, "", "e8=N"), "e8=N")

// Disambiguation.
#let D = "1k6/8/8/8/8/8/4K3/R6R w - - 0 1"
#assert.eq(san(D, "", "Rad1"), "Rad1")
#assert.eq(san(D, "", "a1d1"), "Rad1")
#assert.eq(apply(D, "", "Rd1").ok, false)
#assert.eq(san("1k6/8/8/8/R7/8/8/R3K3 w - - 0 1", "", "a1a3"), "R1a3")

// En passant.
#assert.eq(san("4k3/8/8/3pP3/8/8/8/4K3 w - d6 0 2", "", "exd6"), "exd6")

// Suffixes are ignored on input and computed on output (scholar's mate).
#let S = "e2e4 e7e5 d1h5 b8c6 f1c4 g8f6"
#for t in ("Qxf7#", "Qxf7+", "Qxf7!!", "Qxf7", "h5f7", "Qxf7#?!") {
  assert.eq(san(START, S, t), "Qxf7#")
}
#assert.eq(apply(START, S, "Qxf7").status, "checkmate")

// Broken history.
#let h = apply(START, "e2e4 e2e4", "e5")
#assert.eq(h.ok, false)
#assert.eq(h.error, "bad-history")
#assert.eq(h.at, 1)

apply OK
