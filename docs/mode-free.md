# Free mode

An analysis board: you write the moves of both sides, and nobody replies.

![A Sicilian Najdorf with both sides typed](mode-free.png)

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(mode: "free", eval-bar: true)

1. e4 c5 2. Nf3 d6 3. d4 cxd4 4. Nxd4 Nf6 5. Nc3 a6
```

## How it works

1. Write the whole game, White and Black, in order. Move numbers and
   `{comments}` are optional.
2. Each move is checked for legality, so a typo is caught where it happens.
3. The board shows the final position and the status line says whose move it is.

Use it to write up a game you played, an opening line, or a study, with the
scoresheet, diagrams and share links of the other modes.

## Parameters that matter here

| Parameter | Use it to |
|---|---|
| [`eval-bar`](parameters.md#game) | have Stockfish evaluate the final position |
| [`depth`](parameters.md#game) | set how deep that evaluation searches |
| [`side`](parameters.md#game) | `"black"` turns the board so Black is at the bottom |
| [`fen`](parameters.md#game) | start from a position other than the initial one |
| [`positions`](parameters.md#game) | add a linked page for every position of the game |
| [`layout`](parameters.md#game) | `"record"` for a printable game with a diagram per move |

Stockfish never plays a move here, so `rating` does not apply and `skill`
only weakens the eval bar's search.

## Share links

Under the board, one button per action, with a tag for each site that offers it:

| Button | Sites | Opens |
|---|---|---|
| **Replay the game** | Lichess, Chess.com | the whole game on the analysis board (games from the initial position) |
| Continue from here | Lichess, Chess.com | play on from this position: Lichess against the computer or a friend, Chess.com against a bot (if you played Black, pick the black king next to *Play*) |
| Analyse position | Lichess, Chess.com | the current position on the analysis board |

The first button is the main one (bold, heavier border); tags use each site's colour. See the [share panel](parameters.md#share-panel).

Other modes: [engine](mode-engine.md) · [puzzle](mode-puzzle.md) · [all parameters](parameters.md)
