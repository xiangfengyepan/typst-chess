// Page layouts: "play" (one page, current position) and "record" (printable game).
#import "render.typ": board, scoresheet, eval-bar as draw-eval, status-line, king-square

#let _ink = rgb("#151816")
#let _red = rgb("#c22d33")

#let _squares(ply) = (ply.uci.slice(0, 2), ply.uci.slice(2, 4))

#let _check(fen, status, turn) = {
  if status in ("check", "checkmate") { king-square(fen, turn) } else { none }
}

#let _subtitle(game, opts) = {
  let side = if game.human == "white" { "White" } else { "Black" }
  let s = "Stockfish 11 · depth " + str(opts.depth)
  if opts.skill != none { s += " · skill " + str(opts.skill) }
  s + " · you are " + side
}

/// Result in PGN notation.
#let result(game) = {
  if game.status == "checkmate" { return if game.turn == "w" { "0-1" } else { "1-0" } }
  if game.status in ("stalemate", "draw-50", "draw-repetition", "draw-material") { return "½-½" }
  "*"
}

/// One page: board with status, scoresheet and optional eval bar beside it.
#let play-layout(game, opts) = {
  set page(width: auto, height: auto, margin: 1cm)
  set text(size: 10.5pt)
  let size = 12cm
  let side = 6cm
  let last = if opts.highlight and game.plies.len() > 0 { _squares(game.plies.last()) } else { none }
  let main = stack(
    spacing: 10pt,
    board(game.fen, style: opts.style, flip: opts.flip, coordinates: opts.coordinates,
      last: last, check: _check(game.fen, game.status, game.turn), size: size),
    block(width: size + 0.6cm, status-line(game)),
  )
  let aside = stack(
    spacing: 12pt,
    scoresheet(game, width: side),
    if opts.eval-bar { draw-eval(game.score, side) },
  )
  stack(
    spacing: 14pt,
    block(width: size + side + 1.4cm, {
      text(size: 18pt, weight: "bold")[Game vs Stockfish]
      h(1fr)
      text(size: 9pt, fill: _ink.lighten(35%), _subtitle(game, opts))
    }),
    grid(columns: (auto, side), column-gutter: 0.8cm, main, aside),
  )
}

/// A4 pages: a small diagram after every full move, then the final position.
#let record-layout(game, opts) = {
  set page("a4", margin: 1.6cm)
  set text(size: 10pt)
  let white = if game.human == "white" { "You" } else { "Stockfish" }
  let black = if game.human == "black" { "You" } else { "Stockfish" }
  block({
    text(size: 18pt, weight: "bold")[#white – #black #h(0.4em) #result(game)]
    linebreak()
    text(size: 9pt, fill: _ink.lighten(35%), _subtitle(game, opts))
  })
  v(4pt)

  let parts = game.start.split(" ")
  let num = int(parts.at(5, default: "1"))
  let plies = game.plies
  let groups = ()
  if parts.at(1, default: "w") == "b" and plies.len() > 0 {
    groups.push((none, plies.at(0)))
    plies = plies.slice(1)
  }
  for pair in plies.chunks(2) { groups.push((pair.at(0), pair.at(1, default: none))) }

  let mv(p) = if p == none { […] } else if p.by == "engine" { text(fill: _red, weight: "bold", p.san) } else { p.san }
  let cells = groups.enumerate().map(((i, g)) => {
    let lastp = if g.at(1) != none { g.at(1) } else { g.at(0) }
    let turn = if lastp == g.at(1) { "w" } else { "b" }
    figure(
      board(lastp.fen, style: opts.style, flip: opts.flip, coordinates: opts.coordinates,
        last: if opts.highlight { _squares(lastp) } else { none }, size: 4.6cm),
      caption: [#(num + i). #mv(g.at(0)) #if g.at(1) != none { mv(g.at(1)) }],
      supplement: none,
      numbering: none,
      kind: "chess-diagram",
    )
  })
  grid(columns: (1fr,) * 3, column-gutter: 0.4cm, row-gutter: 0.6cm, ..cells)

  pagebreak(weak: true)
  text(size: 14pt, weight: "bold")[Final position]
  v(6pt)
  let last = if opts.highlight and game.plies.len() > 0 { _squares(game.plies.last()) } else { none }
  board(game.fen, style: opts.style, flip: opts.flip, coordinates: opts.coordinates,
    last: last, check: _check(game.fen, game.status, game.turn), size: 12cm)
  v(8pt)
  block(width: 12.6cm, status-line(game))
  if opts.eval-bar { v(4pt); draw-eval(game.score, 6cm) }
}
