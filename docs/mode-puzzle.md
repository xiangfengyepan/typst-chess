# Puzzle mode

Solve a puzzle from the Lichess puzzle database. A new one every day.

![A Lichess puzzle halfway solved](mode-puzzle.png)

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(mode: "puzzle", rating: 1800)

// your moves go here, for example: Qe6+
```

## How it works

1. Your opponent's move is already played; the status line says which side you
   are and what to find.
2. Type your answer and recompile.
   - **Correct:** the opponent's reply is played, and you find the next move.
   - **Wrong:** a box says the move is not the solution. Delete it and try
     another; the board waits before it.
   - As on Lichess, any move that gives checkmate counts.
3. When the last move is found, the status turns green (`Solved!`) and the
   puzzle's themes (fork, pin, …) appear in the header.

## Choosing a puzzle

| You want | Write |
|---|---|
| The puzzle of the day (the same for everyone) | nothing: `seed: auto` is the default |
| A given day's puzzle | `seed: datetime(year: 2026, month: 12, day: 24)` |
| A fixed puzzle that never changes | `seed: 42` |
| Easier or harder puzzles | `rating: 1800` (±100) or `rating: (2200, 2500)` |

See [seed](parameters.md#seed) and [rating](parameters.md#rating).

## The puzzles

| | |
|---|---|
| Source | [Lichess puzzle database](https://database.lichess.org/#puzzles), CC0 |
| Count | 52,621 |
| Ratings | 1500–3196, about 3,500 per 100-point band up to 2900 |
| Chosen | the most popular and most played puzzles of each band |
| Length | solutions of 1 to 5 moves |
| Rebuild | `python data/build.py lichess_db_puzzle.csv.zst` |

Each puzzle keeps its Lichess id: **Solve on Lichess** in the share panel
opens the same puzzle on lichess.org.

## Not used in this mode

`side`, `depth`, `skill` and `fen` (the puzzle sets the position and your side),
and `eval-bar` (it would give the answer away).

## Share links

Under the board, one button per action, with a tag for each site that offers it:

| Button | Sites | Opens |
|---|---|---|
| **Solve the puzzle** | Lichess | the same puzzle on lichess.org (*Open the puzzle* once solved) |
| More *theme* puzzles | Lichess | puzzles on this puzzle's main theme; only once solved, so it can't give the answer away |
| Analyse position | Lichess, Chess.com | the current position on the analysis board |

The first button is the main one (bold, heavier border); tags use each site's colour. See the [share panel](parameters.md#share-panel).

Other modes: [engine](mode-engine.md) · [free](mode-free.md) · [all parameters](parameters.md)
