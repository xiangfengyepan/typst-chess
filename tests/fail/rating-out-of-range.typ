// expect: no puzzle rated 3500
#import "../../lib.typ": game
#show: game.with(mode: "puzzle", rating: (3500, 3600))
