#import "helpers/plugin.typ": status, START

#let st(fen, moves) = status(fen, moves).status

#assert.eq(st(START, ""), "ongoing")
#assert.eq(status(START, "").turn, "w")
#assert.eq(status(START, "e2e4").turn, "b")
#assert.eq(st(START, "f2f3 e7e5 g2g4 d8h4"), "checkmate")
#assert.eq(st("7k/5Q2/6K1/8/8/8/8/8 b - - 0 1", ""), "stalemate")
#assert.eq(st("8/8/8/4k3/8/8/8/K7 w - - 0 1", ""), "draw-material")
#assert.eq(st("8/8/8/4k3/8/8/8/KB6 w - - 0 1", ""), "draw-material")
#assert.eq(st("8/8/8/4k3/8/8/8/KN6 w - - 0 1", ""), "draw-material")
// Bishops on the same colour (b1 and c8 are both light): draw. Opposite colours: not.
#assert.eq(st("2b5/8/8/4k3/8/8/8/KB6 w - - 0 1", ""), "draw-material")
#assert.eq(st("1b6/8/8/4k3/8/8/8/KB6 w - - 0 1", ""), "ongoing")
#assert.eq(st("8/8/8/4k3/8/8/P7/K7 w - - 0 1", ""), "ongoing")
#assert.eq(st("4k3/8/8/8/8/8/8/4K2R w - - 100 80", ""), "draw-50")
#assert.eq(st(START, "g1f3 g8f6 f3g1 f6g8 g1f3 g8f6 f3g1 f6g8"), "draw-repetition")
#assert.eq(st(START, "g1f3 g8f6 f3g1 f6g8"), "ongoing")
#assert.eq(st(START, "e2e4 f7f6 d1h5"), "check")

status OK
