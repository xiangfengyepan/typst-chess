// expect: invalid fen: too many
#import "../helpers/plugin.typ": status
// 17 white queens would overflow the engine's piece lists.
#status("QQQQQQQQ/QQQQQQQQ/Q7/8/8/8/8/K6k w - - 0 1", "")
