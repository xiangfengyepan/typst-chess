# Engine mode

Play a game against Stockfish 11. This is the default mode.

![Playing White against Stockfish](mode-engine.png)

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(side: "white", depth: 8)

e4 Nc3 Nf3
```

## How it works

1. Write only **your** moves after the `#show` line, separated by spaces.
2. On every compile, Stockfish replays the game and answers each of your moves.
   Its moves are shown in red in the scoresheet.
3. The status line says what happened (`Stockfish played dxe4. Your move.`).
   Add your next move and recompile.

If you play Black, Stockfish makes the first move before you type anything.
An illegal move stops the board at the last legal position, and a red box
lists the legal moves.

## Parameters that matter here

| Parameter | Use it to |
|---|---|
| [`side`](parameters.md#game) | play Black, or let `seed` pick a side with `"random"` |
| [`depth`](parameters.md#game) | make Stockfish search deeper (stronger, slower) |
| [`skill`](parameters.md#game) | weaken Stockfish (0–20) |
| [`seed`](parameters.md#seed) | vary a weakened Stockfish's choices from game to game |
| [`fen`](parameters.md#game) | start from a position of your choice |
| [`eval-bar`](parameters.md#game) | show Stockfish's evaluation beside the board |
| [`layout`](parameters.md#game) | `"record"` for a printable game with a diagram per move |

## Good to know

- The game replays identically as long as the package version, `depth`,
  `skill`, `side`, `seed` and `fen` stay the same. Changing one mid-game can
  change Stockfish's earlier replies.
- `typst watch` (or the web editor) remembers earlier replies, so only the
  newest move is searched. A fresh compile searches every reply again.

## Share links

Under the board, one button per action, with a tag for each site that offers it:

| Button | Sites | Opens |
|---|---|---|
| **Continue from here** | Lichess, Chess.com | play on from this position: Lichess against the computer or a friend, Chess.com against a bot (if you played Black, pick the black king next to *Play*) |
| Replay the game | Lichess, Chess.com | the whole game on the analysis board (games from the initial position) |
| Analyse position | Lichess, Chess.com | the current position on the analysis board |

The first button is the main one (bold, heavier border); tags use each site's colour. See the [share panel](parameters.md#share-panel).

Other modes: [free](mode-free.md) · [puzzle](mode-puzzle.md) · [all parameters](parameters.md)
