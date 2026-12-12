// Getting the game out of the document: PGN, analysis links, selectable FEN/PGN
// boxes and a game.pgn attached to the PDF.
#import "engine.typ": START
#import "puzzle.typ": theme-name

#let _ink = rgb("#151816")

/// Percent-encodes `s` for a URL (RFC 3986 unreserved characters are kept).
#let url-encode(s) = s.clusters().map(c => {
  if c.match(regex("^[A-Za-z0-9._~-]$")) != none { c } else {
    array(bytes(c)).map(b => "%" + upper((if b < 16 { "0" } else { "" }) + str(b, base: 16))).join()
  }
}).join()

/// Result in PGN notation.
#let result(game) = {
  if game.status == "checkmate" { return if game.turn == "w" { "0-1" } else { "1-0" } }
  if game.status in ("stalemate", "draw-50", "draw-repetition", "draw-material") { return "1/2-1/2" }
  "*"
}

/// The moves in PGN movetext: "1. e4 e5 2. Nf3", "24... Bxg3 25. Rxe7".
#let movetext(game, with-result: true) = {
  let parts = game.start.split(" ")
  let num = int(parts.at(5, default: "1"))
  let black = parts.at(1, default: "w") == "b"
  let out = ()
  for (i, p) in game.plies.enumerate() {
    let j = i + if black { 1 } else { 0 }
    let n = num + calc.quo(j, 2)
    if calc.even(j) { out.push(str(n) + ".") } else if i == 0 { out.push(str(n) + "...") }
    out.push(p.san)
  }
  if with-result { out.push(result(game)) }
  out.join(" ")
}

#let _players(game) = {
  if game.at("puzzle", default: none) != none {
    let p = game.puzzle
    let you = "You"
    let opp = "Lichess puzzle " + p.id
    return if game.human == "white" { (you, opp) } else { (opp, you) }
  }
  if game.free { return ("White", "Black") }
  if game.human == "white" { ("You", "Stockfish 11") } else { ("Stockfish 11", "You") }
}

/// The whole game as a PGN file (Seven Tag Roster, plus SetUp/FEN when needed).
#let pgn(game, date: none) = {
  let (w, b) = _players(game)
  let tags = (
    ("Event", if game.at("puzzle", default: none) != none { "Lichess puzzle " + game.puzzle.id } else { "checkmate-me" }),
    ("Site", if game.at("puzzle", default: none) != none { "https://lichess.org/training/" + game.puzzle.id } else { "Typst" }),
    ("Date", if date == none { "????.??.??" } else { date.display("[year].[month].[day]") }),
    ("Round", "-"),
    ("White", w),
    ("Black", b),
    ("Result", result(game)),
  )
  if game.start != START { tags += (("SetUp", "1"), ("FEN", game.start)) }
  let header = tags.map(((k, v)) => "[" + k + " \"" + v.replace("\\", "\\\\").replace("\"", "\\\"") + "\"]")
  header.join("\n") + "\n\n" + movetext(game) + "\n"
}

/// Lichess analysis board at `fen`.
#let lichess-fen(fen) = "https://lichess.org/analysis/" + fen.replace(" ", "_")
/// Lichess analysis board with the game's moves (standard start only).
#let lichess-pgn(game) = "https://lichess.org/analysis/pgn/" + url-encode(movetext(game, with-result: false))
/// Lichess board editor at `fen`; its "Continue from here" plays on against the computer or a friend.
#let lichess-editor(fen) = "https://lichess.org/editor/" + fen.replace(" ", "_")
/// Chess.com analysis board at `fen`.
#let chesscom-fen(fen) = "https://www.chess.com/analysis?fen=" + url-encode(fen)
/// Chess.com game against a bot from `fen` (works signed out too).
#let chesscom-play(fen) = "https://www.chess.com/play/computer?fen=" + url-encode(fen)
/// Chess.com analysis board with the game's moves (standard start only).
#let chesscom-pgn(game) = "https://www.chess.com/analysis?pgn=" + url-encode(movetext(game, with-result: false))

// Each site's own colour: Lichess's primary blue (lila, light theme
// --c-primary: hsl(209 77% 46%)) and the green of chess.com's buttons.
#let _site-colors = (Lichess: rgb("#1b78d0"), "Chess.com": rgb("#5d9948"))

/// One button per action: the action's name, then a tag in the site's colour for
/// every site that offers it, each a link to that site. `sites`: ((site, url), ..).
/// `primary`: the mode's main button, with a heavier border and a bold name.
#let button(action, sites, primary: false) = box(
  stroke: (if primary { 1.3pt } else { 0.7pt }) + _ink,
  radius: 4pt,
  clip: true,
  grid(
    columns: 1 + sites.len(),
    inset: (x: 6pt, y: 4.5pt),
    fill: (x, _) => if x > 0 { _site-colors.at(sites.at(x - 1).at(0), default: _ink) },
    stroke: (x, _) => if x > 0 { (left: 0.7pt + _ink) },
    link(sites.first().at(1), text(size: 8.5pt, fill: _ink, weight: if primary { "bold" } else { "regular" }, action)),
    ..sites.map(((site, url)) => link(url, text(size: 7.5pt, weight: "bold", fill: white, site))),
  ),
)

#let _phases = ("opening", "middlegame", "endgame")

/// The share buttons of `game`, as (action, ((site, url), ..)): first the ones for
/// its mode, then the analysis board every mode has. The first one is the main one.
#let share-links(game) = {
  let puzzle = game.at("puzzle", default: none)
  let replay = if game.plies.len() > 0 and game.start == START {
    (("Replay the game", (("Lichess", lichess-pgn(game)), ("Chess.com", chesscom-pgn(game)))),)
  } else { () }
  let play-on = (("Continue from here", (("Lichess", lichess-editor(game.fen)), ("Chess.com", chesscom-play(game.fen)))),)
  let out = if puzzle != none {
    let solved = game.at("solved", default: false)
    let own = ((if solved { "Open the puzzle" } else { "Solve the puzzle" },
      (("Lichess", "https://lichess.org/training/" + puzzle.id),)),)
    // Themes are only shown once solved: before that the link would give the answer away.
    let themes = puzzle.themes.filter(t => t not in _phases)
    if solved and themes.len() > 0 {
      own.push(("More " + lower(theme-name(themes.first())) + " puzzles",
        (("Lichess", "https://lichess.org/training/" + themes.first()),)))
    }
    own
  } else if game.at("free", default: false) { replay + play-on } else { play-on + replay }
  out + (("Analyse position", (("Lichess", lichess-fen(game.fen)), ("Chess.com", chesscom-fen(game.fen)))),)
}

/// Attaches the PGN to the PDF as game.pgn (pdf.attach in Typst 0.14+, pdf.embed before).
#let attach-pgn(game, date: none) = {
  let d = dictionary(pdf)
  let f = d.at("attach", default: d.at("embed", default: none))
  if f == none { return }
  f("/game.pgn", bytes(pgn(game, date: date)), mime-type: "application/x-chess-pgn",
    description: "The game in PGN, for any chess program")
}

/// The share panel: the buttons of `share-links`, the mode's main one first.
#let panel(game, width: 100%) = block(width: width,
  share-links(game).enumerate().map(((i, (action, sites))) => button(action, sites, primary: i == 0)).join(h(5pt)))
