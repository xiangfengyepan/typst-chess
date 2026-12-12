#import "../src/share.typ": url-encode, movetext, pgn, lichess-fen, lichess-pgn, lichess-editor, chesscom-fen, chesscom-pgn, chesscom-play, panel, share-links
#import "../src/engine.typ": START

#assert.eq(url-encode("1. e4 e5+#"), "1.%20e4%20e5%2B%23")
#assert.eq(url-encode("a/b c"), "a%2Fb%20c")
#assert.eq(url-encode("½"), "%C2%BD")

#let ply(san) = (san: san, uci: "", fen: "", by: "human", score: none)
#let g = (start: START, human: "white", free: false, plies: ("e4", "e5", "Nf3").map(ply),
  fen: "rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2", turn: "b", status: "ongoing")
#assert.eq(movetext(g), "1. e4 e5 2. Nf3 *")
#assert.eq(movetext(g, with-result: false), "1. e4 e5 2. Nf3")
#assert(pgn(g).starts-with("[Event \"checkmate-me\"]"))
#assert(pgn(g).contains("[White \"You\"]\n[Black \"Stockfish 11\"]"))
#assert(not pgn(g).contains("[FEN"))
#assert.eq(lichess-pgn(g), "https://lichess.org/analysis/pgn/1.%20e4%20e5%202.%20Nf3")
#assert.eq(lichess-fen(START), "https://lichess.org/analysis/rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR_w_KQkq_-_0_1")
#assert(chesscom-fen(START).starts-with("https://www.chess.com/analysis?fen=rnbqkbnr%2Fpppppppp"))

// Black to move first: "5... Nc6"; a custom start adds SetUp and FEN tags.
#let b = g + (start: "r1bqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 5", plies: ("Nc6", "Bb5").map(ply))
#assert.eq(movetext(b), "5... Nc6 6. Bb5 *")
#assert(pgn(b).contains("[SetUp \"1\"]\n[FEN \"r1bqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 5\"]"))

// Checkmate result.
#assert.eq(movetext(g + (status: "checkmate", turn: "b")), "1. e4 e5 2. Nf3 1-0")

#panel(g)

// Share links: one button per action with a tag per site; the mode's own first.
#let shape(g) = share-links(g).map(((action, sites)) => action + ": " + sites.map(s => s.at(0)).join(", "))
#let analyse = "Analyse position: Lichess, Chess.com"
#let replay = "Replay the game: Lichess, Chess.com"
#let play-on = "Continue from here: Lichess, Chess.com"
#assert.eq(shape(g), (play-on, replay, analyse))
#assert.eq(shape(g + (free: true)), (replay, play-on, analyse))
// A custom start cannot be replayed from a move list.
#assert.eq(shape(b), (play-on, analyse))
#assert.eq(share-links(g).at(0).at(1).at(0).at(1), lichess-editor(g.fen))
#assert.eq(lichess-editor(START), "https://lichess.org/editor/rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR_w_KQkq_-_0_1")
#assert.eq(chesscom-pgn(g), "https://www.chess.com/analysis?pgn=1.%20e4%20e5%202.%20Nf3")
#assert.eq(share-links(g).at(1).at(1).at(1).at(1), chesscom-pgn(g))
#assert.eq(share-links(g).at(0).at(1).at(1).at(1), chesscom-play(g.fen))
#assert.eq(chesscom-play(START), "https://www.chess.com/play/computer?fen=rnbqkbnr%2Fpppppppp%2F8%2F8%2F8%2F8%2FPPPPPPPP%2FRNBQKBNR%20w%20KQkq%20-%200%201")

// Puzzles: the puzzle itself, and once solved, more puzzles on its theme.
#let pz = (id: "abcde", themes: ("middlegame", "fork", "pin"))
#let pg = g + (puzzle: pz, solved: false)
#assert.eq(shape(pg), ("Solve the puzzle: Lichess", analyse))
#assert.eq(share-links(pg).at(0).at(1).at(0).at(1), "https://lichess.org/training/abcde")
#assert.eq(shape(pg + (solved: true)), ("Open the puzzle: Lichess", "More fork puzzles: Lichess", analyse))
#assert.eq(share-links(pg + (solved: true)).at(1).at(1).at(0).at(1), "https://lichess.org/training/fork")
