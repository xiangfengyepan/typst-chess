# Record

`layout: "record"` turns the game into a printable record on A4 pages: a small
diagram after every move, then the final position on a page of its own. It
works in every mode.

| Moves | Final position |
|---|---|
| ![Page 1 of a record: twelve diagrams, one per move, with captions](record-moves.png) | ![Page 2 of a record: the final position, the status line and the share panel](record-final.png) |

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(layout: "record", board: "tournament", depth: 6)

d4 c4 Nc3 Bg5 e3 Nf3
Nxe5 Nxc4 Bd3 O-O e4 e5
```

This is [`examples/record.typ`](../examples/record.typ). The moves are typed
the same way as in the play layout; only the output changes.

## What is on the pages

| Part | What it shows |
|---|---|
| Title | The players and the result, such as `You – Stockfish 1-0` |
| Subtitle | The settings: engine depth and skill, free play, or the puzzle and its rating |
| Diagrams | One per full move, three to a row, with the move's squares tinted |
| Captions | The move number and both moves: `6. Nf3 c6`. Stockfish's moves (or the puzzle opponent's) are in red |
| Final position | A large board with the last move and any check marked |
| Status | How the game stands (`Stockfish played Nb6. Your move.`), and any error box |
| Share panel | Lichess and Chess.com links (`share: false` hides it) |

A game that starts with Black to move begins with `1. … e5`. A game that ends
on White's move gets a last diagram with only White's move in its caption.

## Players in the title

| Mode | White – Black |
|---|---|
| engine, playing White | You – Stockfish |
| engine, playing Black | Stockfish – You |
| free | White – Black |
| puzzle | You and Puzzle *id*, on the side you solve for |

## Parameters that change the record

| Parameter | Effect on the record |
|---|---|
| [`board`](parameters.md#board-styles) | Colours of every diagram. `"print"` (hatched dark squares) prints best in black and white |
| [`flip`](parameters.md#game) | Which side is at the bottom of every diagram |
| [`coordinates`](parameters.md#game) | Files and ranks around every diagram |
| [`highlight`](parameters.md#game) | Tinted last-move squares |
| [`eval-bar`](parameters.md#game) | An evaluation bar beside the final position (engine and free modes) |
| [`share`](parameters.md#share-panel) | The share panel under the final position, and the attached `game.pgn` |

`positions` does not apply: the record already shows every position.

See also: [all parameters](parameters.md) · modes: [engine](mode-engine.md) · [free](mode-free.md) · [puzzle](mode-puzzle.md) · [board](board.md)
