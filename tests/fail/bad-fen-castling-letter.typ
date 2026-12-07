// expect: invalid fen: castling
#import "../helpers/plugin.typ": status
// Chess960-style castling letters are not supported.
#status("4k3/8/8/8/8/8/8/R3K3 w A - 0 1", "")
