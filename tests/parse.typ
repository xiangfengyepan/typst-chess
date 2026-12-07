#import "../src/parse.typ": tokens, to-plain

#assert.eq(tokens[e4 Nf3 Bb5], ("e4", "Nf3", "Bb5"))
#assert.eq(tokens[], ())
#assert.eq(tokens(none), ())

// Numbered lines become enum items in markup; their numbers are dropped.
#let numbered = [
1. e4 e5
2. Nf3 Nc6
]
#assert.eq(tokens(numbered), ("e4", "e5", "Nf3", "Nc6"))

// Move numbers glued to moves; Typst turns "..." into "…".
#assert.eq(tokens[1.e4 1...e5 2.Nf3], ("e4", "e5", "Nf3"))
#assert.eq(tokens[1. e4 1... e5], ("e4", "e5"))
#assert.eq(tokens[1. e4 e5 2. ... Nf6], ("e4", "e5", "Nf6"))
#assert.eq(tokens("3. ... d5 4. .. c4"), ("d5", "c4"))

// Mate must be escaped in markup; castling, promotion, annotations survive.
#assert.eq(tokens[Qxf7\#], ("Qxf7#",))
#assert.eq(tokens[O-O-O e8=Q exd5! Nf3+], ("O-O-O", "e8=Q", "exd5!", "Nf3+"))

// Comments and results are dropped.
#assert.eq(tokens[e4 {good move} e5], ("e4", "e5"))
#assert.eq(tokens[e4 e5 1-0], ("e4", "e5"))
#assert.eq(tokens[e4 1/2-1/2], ("e4",))
#assert.eq(tokens[e4 ½-½], ("e4",))
#assert.eq(tokens[e4 0-1 \*], ("e4",))

// Paragraph breaks, line breaks and emphasis are just separators.
#let para = [
e4 e5

Nf3 \
Nc6 _Bb5_ *a6*
]
#assert.eq(tokens(para), ("e4", "e5", "Nf3", "Nc6", "Bb5", "a6"))

// A string works too.
#assert.eq(tokens("d4 d5"), ("d4", "d5"))

parse OK
