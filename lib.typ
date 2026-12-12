// checkmate-me — play chess against Stockfish 11 inside a Typst document.
// GPL-3.0-or-later.

#import "src/engine.typ": START
#import "src/parse.typ": tokens
#import "src/play.typ": run, run-free, pick-side
#import "src/themes.typ": theme
#import "src/render.typ": board as _draw-board
#import "src/layout.typ": play-layout, record-layout
#import "src/puzzle.typ": pick, run-puzzle, rating-range

#let _is-int(x, lo, hi) = type(x) == int and x >= lo and x <= hi
#let _day(d) = d.year() * 10000 + d.month() * 100 + d.day()

/// Show rule: `#show: game.with(...)`, then type your moves in the document body.
/// `mode: "engine"`: you play `side` and Stockfish answers. `mode: "free"`: you
/// write the moves of both sides (still checked for legality); `side` only sets
/// which way the board faces. `mode: "puzzle"`: solve a Lichess puzzle chosen by
/// `seed` (default: today's date) and `rating`.
///
/// `seed`: auto, an integer or a datetime. In puzzle mode auto means today, so the
/// puzzle changes every day; elsewhere auto means 0. It decides `side: "random"`
/// and which move Stockfish picks when `skill` is set.
#let game(
  mode: "engine",
  side: "white",
  depth: 8,
  skill: none,
  board: "print",
  pieces: "cburnett",
  coordinates: true,
  flip: auto,
  highlight: true,
  eval-bar: false,
  positions: false,
  fen: none,
  seed: auto,
  rating: auto,
  share: true,
  layout: "play",
  body,
) = {
  assert(side in ("white", "black", "random"),
    message: "side must be \"white\", \"black\" or \"random\", got " + repr(side))
  assert(_is-int(depth, 1, 20), message: "depth must be an integer from 1 to 20, got " + repr(depth))
  assert(skill == none or _is-int(skill, 0, 20),
    message: "skill must be none or an integer from 0 to 20, got " + repr(skill))
  assert(mode in ("engine", "free", "puzzle"),
    message: "mode must be \"engine\", \"free\" or \"puzzle\", got " + repr(mode))
  assert(layout in ("play", "record"), message: "layout must be \"play\" or \"record\", got " + repr(layout))
  assert(pieces == "cburnett", message: "pieces: only \"cburnett\" is available, got " + repr(pieces))
  assert(flip == auto or type(flip) == bool, message: "flip must be auto, true or false")
  assert(type(coordinates) == bool, message: "coordinates must be true or false")
  assert(type(highlight) == bool, message: "highlight must be true or false")
  assert(type(eval-bar) == bool, message: "eval-bar must be true or false")
  assert(type(positions) == bool, message: "positions must be true or false")
  assert(seed == auto or type(seed) in (int, datetime), message: "seed must be auto, an integer or a datetime, got " + repr(seed))
  assert(type(share) == bool, message: "share must be true or false")
  assert(
    rating == auto or type(rating) == int
      or (type(rating) == array and rating.len() == 2 and rating.all(r => type(r) == int) and rating.at(0) <= rating.at(1)),
    message: "rating must be auto, an integer or (min, max), got " + repr(rating),
  )
  assert(rating == auto or mode == "puzzle",
    message: "rating chooses puzzles and needs mode: \"puzzle\"; for a weaker engine use skill")
  assert(fen == none or type(fen) == str, message: "fen must be none or a FEN string")

  let style = theme(board)
  let daily = if type(seed) == datetime { seed } else if seed == auto and mode == "puzzle" { datetime.today() } else { none }
  let seed = if daily != none { _day(daily) } else if seed == auto { 0 } else { seed }
  let human = pick-side(side, seed)
  let start = if fen == none { START } else { fen }
  let g = if mode == "puzzle" {
    assert(fen == none, message: "fen does not apply to mode: \"puzzle\"; the puzzle sets the position")
    let (lo, hi) = rating-range(rating)
    run-puzzle(tokens(body), pick(seed, lo, hi))
  } else if mode == "free" {
    run-free(tokens(body), start, depth, skill, analyse: eval-bar, seed: seed)
  } else {
    run(tokens(body), human, start, depth, skill, seed: seed)
  }
  if mode == "puzzle" { human = g.human }
  let opts = (
    free: mode == "free",
    depth: depth,
    skill: skill,
    style: style,
    coordinates: coordinates,
    flip: if flip == auto { human == "black" } else { flip },
    highlight: highlight,
    eval-bar: eval-bar and mode != "puzzle", // the bar would give the answer away
    positions: positions,
    share: share,
    daily: daily,
  )
  if layout == "play" { play-layout(g, opts) } else { record-layout(g, opts) }
}

/// A standalone diagram of a FEN position.
#let board(fen, board: "print", flip: false, coordinates: true, size: 8cm) = {
  _draw-board(fen, style: theme(board), flip: flip, coordinates: coordinates, size: size)
}
