// expect: invalid fen: the side not to move is in check
#import "../helpers/plugin.typ": status
// White to move, but Black's king on e8 is attacked by the rook on e1.
#status("4k3/8/8/8/8/8/8/K3R3 w - - 0 1", "")
