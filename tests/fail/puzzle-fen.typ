// expect: fen does not apply to mode: "puzzle"
#import "../../lib.typ": game
#show: game.with(mode: "puzzle", fen: "8/8/8/8/8/8/8/K6k w - - 0 1")
