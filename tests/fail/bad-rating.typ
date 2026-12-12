// expect: rating must be auto, an integer or (min, max)
#import "../../lib.typ": game
#show: game.with(mode: "puzzle", rating: (2000, 1500))
