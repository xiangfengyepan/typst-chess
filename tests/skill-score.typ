// With a skill level, the reported score must be a real evaluation, never mate 0
// (Stockfish's skill pick can be a move whose score is -VALUE_INFINITE).
#import "helpers/plugin.typ": e, START

#let positions = (
  START,
  "r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4",
  "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1",
)
#for fen in positions {
  for skill in range(0, 8) {
    let r = json(e.think(bytes(fen), bytes(""), bytes("8"), bytes(str(skill)), bytes("0")))
    assert(r.score != (mate: 0), message: "skill " + str(skill) + " gave mate 0 on " + fen)
    if "cp" in r.score { assert(calc.abs(r.score.cp) < 3000, message: repr(r)) }
  }
}

skill score OK
