#import "../src/puzzle.typ": decode, count, min-rating, max-rating, pick, rating-range
#import "../src/engine.typ": apply

#assert(count > 50000)
#assert.eq(min-rating, 1500)
#assert(max-rating > 3000)

// Every solution move of a sample of puzzles is legal in the decoded position.
#for i in range(0, count, step: 499) {
  let p = decode(i)
  assert.eq(p.id.len(), 5)
  assert(p.moves.len() >= 2 and calc.even(p.moves.len()), message: repr(p))
  let done = ()
  for m in p.moves {
    let r = apply(p.fen, done, m)
    assert(r.ok, message: "puzzle " + p.id + " move " + m + " illegal in " + p.fen)
    done.push(r.uci)
  }
}

// Ratings are sorted and the picks stay inside the range.
#for (lo, hi) in ((1500, 1600), (2000, 2100), (2800, 3300)) {
  for s in range(5) {
    let p = pick(s, lo, hi)
    assert(p.rating >= lo and p.rating <= hi)
  }
}
#assert.eq(rating-range(1800), (1700, 1900))
#assert.eq(pick(20261212, 1500, 3300), pick(20261212, 1500, 3300))
#assert.ne(pick(20261212, 1500, 3300).id, pick(20261213, 1500, 3300).id)
