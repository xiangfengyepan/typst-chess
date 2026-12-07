// Drawing: board diagram, scoresheet, eval bar, status and error messages.

#let _ink = rgb("#151816")
#let _red = rgb("#c22d33")
#let _files = "abcdefgh"

#let _pieces = {
  let d = (:)
  for c in ("w", "b") {
    for p in ("K", "Q", "R", "B", "N", "P") {
      d.insert(c + p, read("../pieces/cburnett/" + c + p + ".svg", encoding: none))
    }
  }
  d
}

/// Square name → FEN piece letter, for every occupied square.
#let parse-fen(fen) = {
  let out = (:)
  let rows = fen.split(" ").at(0).split("/")
  for (i, row) in rows.enumerate() {
    let file = 0
    for ch in row.clusters() {
      if ch.match(regex("\d")) != none { file += int(ch) } else {
        out.insert(_files.at(file) + str(8 - i), ch)
        file += 1
      }
    }
  }
  out
}

/// Square of the king of `color` ("w" | "b").
#let king-square(fen, color) = {
  let want = if color == "w" { "K" } else { "k" }
  for (sq, p) in parse-fen(fen) { if p == want { return sq } }
  none
}

/// A board diagram. `last`: (from, to) squares to tint; `check`: king square to tint.
#let board(fen, style: none, flip: false, coordinates: true, last: none, check: none, size: 8cm) = {
  let pos = parse-fen(fen)
  let s = size / 8
  let hl = if last == none { () } else { last }
  let cells = ()
  for i in range(8) {
    for j in range(8) {
      let rank = if flip { i + 1 } else { 8 - i }
      let file = if flip { 7 - j } else { j }
      let name = _files.at(file) + str(rank)
      let dark = calc.rem(file + rank - 1, 2) == 0
      let p = pos.at(name, default: none)
      cells.push(box(width: s, height: s, fill: if dark { style.dark } else { style.light }, {
        if name in hl { place(rect(width: s, height: s, fill: style.highlight, stroke: none)) }
        if name == check { place(rect(width: s, height: s, fill: style.check, stroke: none)) }
        if p != none {
          let key = (if upper(p) == p { "w" } else { "b" }) + upper(p)
          place(center + horizon, image(_pieces.at(key), format: "svg", width: s * 0.92))
        }
      }))
    }
  }
  let squares = box(stroke: 1.2pt + style.border, grid(columns: (s,) * 8, rows: (s,) * 8, ..cells))
  if not coordinates { return squares }
  let lab(t) = text(size: calc.max(6pt, s / 4.2), fill: _ink.lighten(30%), t)
  let ranks = range(8).map(i => if flip { str(i + 1) } else { str(8 - i) })
  let files = range(8).map(j => if flip { _files.at(7 - j) } else { _files.at(j) })
  grid(
    columns: (auto, auto),
    column-gutter: 3pt,
    row-gutter: 3pt,
    grid(rows: (s,) * 8, align: horizon + right, ..ranks.map(lab)),
    squares,
    [],
    grid(columns: (s,) * 8, align: center, ..files.map(lab)),
  )
}

#let _engine-move(t) = text(fill: _red, weight: "bold", t)

/// Move list: number, White, Black. Engine moves in red.
#let scoresheet(game, width: 6cm) = block(width: width, {
  let parts = game.start.split(" ")
  let num = int(parts.at(5, default: "1"))
  let black-first = parts.at(1, default: "w") == "b"
  let cells = ()
  let plies = game.plies.map(p => if p.by == "engine" { _engine-move(p.san) } else { p.san })
  if black-first { plies = ([…],) + plies }
  for (i, pair) in plies.chunks(2).enumerate() {
    cells.push(text(fill: _ink.lighten(40%), str(num + i) + "."))
    cells.push(pair.at(0))
    cells.push(pair.at(1, default: []))
  }
  let you = text(size: 0.8em, fill: _ink.lighten(40%))[(you)]
  table(
    columns: (auto, 1fr, 1fr),
    stroke: (x, y) => (bottom: if y == 0 { 1pt + _ink } else { 0.4pt + _ink.lighten(80%) }),
    inset: (x: 4pt, y: 4pt),
    table.header([], [*White* #if game.human == "white" { you }], [*Black* #if game.human == "black" { you }]),
    ..cells,
  )
})

/// Horizontal evaluation bar from White's point of view (white share = White better).
#let eval-bar(score, width) = {
  let share = 0.5
  let label = "0.00"
  if score != none and "mate" in score {
    share = if score.mate > 0 { 1.0 } else { 0.0 }
    label = (if score.mate > 0 { "M" } else { "−M" }) + str(calc.abs(score.mate))
  } else if score != none {
    share = 0.5 + calc.clamp(score.cp / 1000, -0.5, 0.5)
    let v = score.cp / 100
    label = (if v > 0 { "+" } else if v < 0 { "−" } else { "" }) + str(calc.round(calc.abs(v), digits: 2))
  }
  stack(
    spacing: 3pt,
    box(width: width, height: 7pt, fill: _ink, radius: 2pt, clip: true,
      box(width: width * share, height: 7pt, fill: white, stroke: (right: 0.6pt + _ink))),
    text(size: 8pt, fill: _ink.lighten(30%))[Evaluation #label],
  )
}

/// The one-line game status, as plain text.
#let status-text(game) = {
  let me = if game.human == "white" { "w" } else { "b" }
  let s = game.status
  if s == "checkmate" { return if game.turn == me { "Checkmate. Stockfish wins." } else { "Checkmate. You win." } }
  if s == "stalemate" { return "Stalemate. Draw." }
  if s == "draw-50" { return "Draw by the fifty-move rule." }
  if s == "draw-repetition" { return "Draw by threefold repetition." }
  if s == "draw-material" { return "Draw by insufficient material." }
  let out = if game.turn != me { "Stockfish to move." } else if game.plies.len() > 0 and game.plies.last().by == "engine" {
    "Stockfish played " + game.plies.last().san + ". Your move."
  } else { "Your move." }
  if s == "check" { out += " Check." }
  out
}

/// The error message for the moves the player typed, or none.
#let error-text(game) = {
  let e = game.error
  if e == none { return none }
  if e.kind == "over" { return "The game is over; “" + e.token + "” and later moves were ignored." }
  let msg = "Illegal move “" + e.token + "” (your move " + str(e.index + 1) + "). Legal moves: " + e.legal.join(", ") + "."
  if not e.last {
    msg += " If you changed depth, skill, side or fen, or upgraded the package, Stockfish's earlier replies may differ."
  }
  msg
}

/// Status line plus error box.
#let status-line(game) = {
  block(stroke: (left: 2.5pt + rgb("#e5484d")), inset: (left: 8pt, y: 3pt), status-text(game))
  let err = error-text(game)
  if err != none {
    block(stroke: 1pt + rgb("#e5484d"), fill: rgb("#e5484d").transparentize(92%), inset: 8pt, radius: 3pt, width: 100%, err)
  }
}
