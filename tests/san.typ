#import "helpers/plugin.typ": think, START

#let m = think("6k1/5ppp/8/8/8/8/5PPP/R5K1 w - - 0 1", "", 3)
#assert.eq(m.san, "Ra8#")
#assert.eq(m.status, "checkmate")

#let r = think(START, "e2e4", 4)
#assert(r.san.len() >= 2, message: repr(r))
#assert.eq(r.status, "ongoing")

think SAN OK
