// checkmate-me — play chess against Stockfish 11 inside a Typst document.
// GPL-3.0-or-later.

#import "src/engine.typ": START
#import "src/parse.typ": tokens
#import "src/play.typ": run, pick-side
#import "src/themes.typ": theme
#import "src/render.typ": board as _draw-board
#import "src/layout.typ": play-layout, record-layout

#let _is-int(x, lo, hi) = type(x) == int and x >= lo and x <= hi

/// Show rule: `#show: game.with(...)`, then type your moves in the document body.
#let game(
  side: "white",
  depth: 8,
  skill: none,
  board: "print",
  pieces: "cburnett",
  coordinates: true,
  flip: auto,
  highlight: true,
  eval-bar: false,
  fen: none,
  seed: 0,
  layout: "play",
  body,
) = {
  assert(side in ("white", "black", "random"),
    message: "side must be \"white\", \"black\" or \"random\", got " + repr(side))
  assert(_is-int(depth, 1, 20), message: "depth must be an integer from 1 to 20, got " + repr(depth))
  assert(skill == none or _is-int(skill, 0, 20),
    message: "skill must be none or an integer from 0 to 20, got " + repr(skill))
  assert(layout in ("play", "record"), message: "layout must be \"play\" or \"record\", got " + repr(layout))
  assert(pieces == "cburnett", message: "pieces: only \"cburnett\" is available, got " + repr(pieces))
  assert(flip == auto or type(flip) == bool, message: "flip must be auto, true or false")
  assert(type(coordinates) == bool, message: "coordinates must be true or false")
  assert(type(highlight) == bool, message: "highlight must be true or false")
  assert(type(eval-bar) == bool, message: "eval-bar must be true or false")
  assert(type(seed) == int, message: "seed must be an integer")
  assert(fen == none or type(fen) == str, message: "fen must be none or a FEN string")

  let style = theme(board)
  let human = pick-side(side, seed)
  let start = if fen == none { START } else { fen }
  let g = run(tokens(body), human, start, depth, skill)
  let opts = (
    depth: depth,
    skill: skill,
    style: style,
    coordinates: coordinates,
    flip: if flip == auto { human == "black" } else { flip },
    highlight: highlight,
    eval-bar: eval-bar,
  )
  if layout == "play" { play-layout(g, opts) } else { record-layout(g, opts) }
}

/// A standalone diagram of a FEN position.
#let board(fen, board: "print", flip: false, coordinates: true, size: 8cm) = {
  _draw-board(fen, style: theme(board), flip: flip, coordinates: coordinates, size: size)
}
