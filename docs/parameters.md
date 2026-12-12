# Parameters

Every parameter of `game` (the show rule) and `board` (the standalone diagram).
All of them are optional.

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(mode: "engine", side: "black", skill: 5)
```

Modes: [engine](mode-engine.md) · [free](mode-free.md) · [puzzle](mode-puzzle.md)

## `game`

| Parameter | Accepts | Default | Modes | What it does |
|---|---|---|---|---|
| `mode` | `"engine"`, `"free"`, `"puzzle"` | `"engine"` | — | What the document is: a game against Stockfish, an analysis board where you type both sides, or a Lichess puzzle. |
| `side` | `"white"`, `"black"`, `"random"` | `"white"` | engine, free | The side you play. `"random"` is decided by `seed` (even: White, odd: Black). In free mode it only sets which way the board faces. |
| `depth` | integer 1–20 | `8` | engine, free | How many plies Stockfish searches. Higher is stronger and slower; `engine/bench.ps1` times each depth. In free mode it is only used by the eval bar. |
| `skill` | `none` or integer 0–20 | `none` | engine | Stockfish's Skill Level. `none` is full strength; `0` is the weakest. A weakened Stockfish sometimes picks a worse move on purpose, which `seed` decides. |
| `board` | `"print"`, `"walnut"`, `"tournament"`, `"ice"` or a dictionary | `"print"` | all | Square colours. See [board styles](#board-styles). |
| `pieces` | `"cburnett"` | `"cburnett"` | all | Piece set. Only one so far. |
| `coordinates` | `true`, `false` | `true` | all | Files a–h and ranks 1–8 around the board. |
| `flip` | `auto`, `true`, `false` | `auto` | all | `auto` puts your side at the bottom (in a puzzle, the side you solve for). `true` puts Black at the bottom, `false` White. |
| `highlight` | `true`, `false` | `true` | all | Tints the from- and to-squares of the last move. |
| `eval-bar` | `true`, `false` | `false` | engine, free | A vertical evaluation bar left of the board, from White's side. In engine mode it shows Stockfish's score after its last reply; in free mode Stockfish evaluates the final position at `depth`. Ignored in puzzles, where it would give the answer away. |
| `positions` | `true`, `false` | `false` | all | Adds one page per position after the main page. Each move in the scoresheet becomes a link to its page, which has buttons to step back and forward. |
| `fen` | `none` or a FEN string | `none` | engine, free | Start from this position instead of the initial one. Not allowed in puzzle mode (the puzzle sets the position). |
| `seed` | `auto`, integer, `datetime` | `auto` | all | Puzzle mode: which puzzle. Other modes: `side: "random"` and a weakened Stockfish's choices. See [seed](#seed). |
| `rating` | `auto`, integer, `(min, max)` | `auto` | puzzle | Puzzle difficulty. See [rating](#rating). Any other mode refuses it (use `skill` for a weaker engine). |
| `share` | `true`, `false` | `true` | all | The [share panel](#share-panel) under the board, and `game.pgn` attached to the PDF. |
| `layout` | `"play"`, `"record"` | `"play"` | all | `"play"`: one page with the current position, sized to its content. `"record"`: A4 pages with a small diagram after every full move, then the final position. See [record](record.md). |

### Board styles

| Value | Light squares | Dark squares |
|---|---|---|
| `"print"` | white | hatched, as in chess books |
| `"walnut"` | `#ecd3a8` | `#9b6a3c` |
| `"tournament"` | `#eceed4` | `#6f8f5a` |
| `"ice"` | `#e3edf3` | `#7e9cb4` |
| a dictionary | any of the keys below; the rest comes from `"print"` | |

| Dictionary key | What it colours |
|---|---|
| `light` | light squares (a colour, gradient or tiling) |
| `dark` | dark squares |
| `border` | the line around the board |
| `highlight` | the last move's squares |
| `check` | the square of a king in check |

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(board: (light: rgb("#f0e9dc"), dark: rgb("#5b7c99")))
```

### Seed

| `seed` | Puzzle mode | Engine and free mode |
|---|---|---|
| `auto` | today's date: the puzzle of the day, the same for everyone | `0` |
| integer | a fixed puzzle | that number |
| `datetime(…)` | the puzzle of that day | the date as a number (`20261224`) |

At full strength (`skill: none`) Stockfish ignores the seed, so it only
changes a game through `side: "random"` or a weakened Stockfish. Changing it in
the middle of a game can change Stockfish's earlier replies, and one of your
later moves may then become illegal.

### Rating

| `rating` | Puzzles chosen from |
|---|---|
| `auto` | all of them, 1500–3196 |
| `1800` | 1700–1900 (100 points either side) |
| `(2200, 2500)` | 2200–2500 |

A range with no puzzles in it is an error that names the available range.

### Share panel

Under the board, one button per action. Each button names the action, then has
a tag for every site that offers it: click **Lichess** or **Chess.com**. The
first button is the main one for the mode: its name is bold and its border heavier. Each site's tag has that site's colour: Lichess blue, Chess.com green. The mode's own
buttons come first, then *Analyse position*, which every mode has.

| Button | Sites | Engine | Free | Puzzle | Opens |
|---|---|---|---|---|---|
| **Continue from here** | Lichess, Chess.com | 1st | 2nd | | a game from the current position: on Lichess the board editor, whose *Continue from here* plays on against the computer or a friend; on Chess.com a game against a bot (no account needed) ³ |
| **Replay the game** | Lichess, Chess.com | 2nd ¹ | 1st ¹ | | the analysis board with the whole game, to step through |
| **Solve the puzzle** | Lichess | | | 1st | the same puzzle on lichess.org (*Open the puzzle* once solved) |
| **More *theme* puzzles** | Lichess | | | 2nd ² | Lichess puzzles on the puzzle's main theme, such as forks |
| **Analyse position** | Lichess, Chess.com | last | last | last | the current position on the analysis board |

¹ When there are moves and the game started from the initial position.
² Only once the puzzle is solved: before that the theme would give the answer away.
³ Chess.com seats you as White; if you played Black, pick the black king next to *Play* first.

To copy the FEN or the moves, open a button's page: Lichess and Chess.com
show both there. The PDF also carries the whole game, with headers, as an
attached `game.pgn` file (in the attachments panel of most PDF viewers).

## `board`

A diagram of one position, without a game. Pictures and more examples: [board](board.md).

```typst
#import "@preview/checkmate-me:0.2.0": board
#board("r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4", board: "walnut")
```

| Parameter | Accepts | Default | What it does |
|---|---|---|---|
| `fen` (positional) | a FEN string | required | The position to draw. |
| `board` | as for `game` | `"print"` | Square colours. |
| `flip` | `true`, `false` | `false` | `true` puts Black at the bottom. |
| `coordinates` | `true`, `false` | `true` | Files and ranks around the board. |
| `size` | a length | `8cm` | Width of the board, without the coordinates. |
