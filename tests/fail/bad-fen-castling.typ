// expect: invalid fen: castling
#import "../helpers/plugin.typ": status
// Castling rights left in after the rooks were removed.
#status("8/8/4k3/8/8/8/4K3/4Q3 w KQkq - 0 1", "")
