# Board

`board` draws one position from a FEN string, with no game around it: a
diagram for notes, an article, a worksheet or a book.

![The position after 1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 on a walnut board](board-walnut.png)

```typst
#import "@preview/checkmate-me:0.2.0": board
#board("r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4", board: "walnut")
```

It needs no moves and runs no engine, so it compiles instantly and can be
used as many times as you like in one document.

## Parameters

| Parameter | Accepts | Default | What it does |
|---|---|---|---|
| `fen` (first, positional) | a FEN string | required | The position. Only the piece placement (the first field) is used. |
| `board` | `"print"`, `"walnut"`, `"tournament"`, `"ice"` or a dictionary | `"print"` | Square colours. |
| `flip` | `true`, `false` | `false` | `true` puts Black at the bottom. |
| `coordinates` | `true`, `false` | `true` | Files a–h and ranks 1–8 around the board. |
| `size` | a length | `8cm` | Width of the board, without the coordinates. |

## Board styles

![The same position on the print, walnut, tournament and ice boards](board-styles.png)

A dictionary picks your own colours. Any key left out comes from `"print"`:

| Key | What it colours |
|---|---|
| `light` | light squares |
| `dark` | dark squares |
| `border` | the line around the board |
| `highlight` | last-move squares (used by `game`) |
| `check` | a king in check (used by `game`) |

## Options

![Flipped, without coordinates, and with custom colours](board-options.png)

```typst
#import "@preview/checkmate-me:0.2.0": board
#let fen = "r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4"

#board(fen, board: "tournament", flip: true, size: 4cm)
#board(fen, board: "tournament", coordinates: false, size: 4cm)
#board(fen, board: (light: rgb("#f0e9dc"), dark: rgb("#5b7c99")), size: 4cm)
```

## Several diagrams in a row

```typst
#import "@preview/checkmate-me:0.2.0": board
#grid(
  columns: 3,
  column-gutter: 1em,
  board("rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1", size: 4.5cm),
  board("rnbqkbnr/pppp1ppp/8/4p3/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2", size: 4.5cm),
  board("rnbqkbnr/pppp1ppp/8/4p3/4P3/5N2/PPPP1PPP/RNBQKB1R b KQkq - 1 2", size: 4.5cm),
)
```

See also: [all parameters](parameters.md) · modes: [engine](mode-engine.md) · [free](mode-free.md) · [puzzle](mode-puzzle.md)
