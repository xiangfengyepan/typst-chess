# checkmate-me

Play chess against **Stockfish** inside your Typst document. Type your move,
recompile, and Stockfish answers on the page. Or solve a **puzzle of the day**
from the Lichess puzzle database.

![A recording of examples/game.typ: the page after each of White's 50 moves, ending in 50. Rd8#](docs/game.svg)

The animation is a recording of [`examples/game.typ`](examples/game.typ): each
frame is the page Typst produced after one more of White's moves was typed.
Only White's moves are in the file; every Black move is Stockfish's own reply.

![Four examples: playing White with the eval bar, playing Black against a weaker engine, free play, and starting from a FEN position](docs/examples.png)

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game

e4
```

Stockfish 11 runs as a WebAssembly plugin compiled into the package, so it works
everywhere Typst runs (CLI, typst.app web editor) with nothing else to install.

## Modes

| | Mode | You write |
|---|---|---|
| ![Engine mode: playing White against Stockfish](docs/mode-engine.png) | [`mode: "engine"`](docs/mode-engine.md) (default)<br>Play against Stockfish. | Your moves only; Stockfish replies. |
| ![Free mode: a Sicilian with both sides typed](docs/mode-free.png) | [`mode: "free"`](docs/mode-free.md)<br>Analysis board, no opponent. | The moves of both sides. |
| ![Puzzle mode: a Lichess puzzle halfway solved](docs/mode-puzzle.png) | [`mode: "puzzle"`](docs/mode-puzzle.md)<br>A new puzzle every day. | Your answers; the opponent's moves are played for you. |

## How to play

1. Write your moves in the body, after the `#show` line, separated by spaces.
   Only **your** moves: Stockfish's replies are worked out on every compile.
2. Recompile. The page shows the board, the scoresheet and the status line
   (`Stockfish played Nc6. Your move.`).
3. Add your next move at the end and recompile again.

With `positions: true`, every move in the scoresheet is a link: click it to jump
to a page with the position after that move, with buttons to step back and
forward through the game.

Play with `typst watch game.typ` (or the web editor's live preview): Typst then
remembers Stockfish's earlier replies and only searches the newest one.

**Compiling from scratch is slower.** A fresh `typst compile`, reopening a project
in the web editor, or the first compile after an upgrade searches every engine
move again, which can take a minute for a long game.

## Writing moves

Moves use **algebraic notation**, as described in Appendix C of the
[FIDE Laws of Chess](https://www.fide.com/FIDE/handbook/LawsOfChess.pdf)
(official PDF, page 18; the current edition is in the
[FIDE Handbook](https://handbook.fide.com/chapter/E012023)). The usual ways of
writing it are all accepted and can be mixed:

| Form | Examples |
|---|---|
| Short algebraic | `e4 Nf3 Bb5 O-O exd5 e8=Q Rad1 R1a3` |
| As on a FIDE scoresheet | `0-0 0-0-0 d8Q exd6 e.p. Qxf7++` |
| Long algebraic | `e2-e4 Ng1-f3 e4xd5 e7-e8=Q` |
| Coordinates | `e2e4 g1f3 e7e8q` |

- Move numbers, `{comments}`, results and draw offers `(=)` are ignored:
  `1. e4 2. Nf3 {main line} 1-0`. Numbered lines (`1. e4`) are fine too.
- `+`, `!` and `?` may be added or left out.
- Typst markup reads `#` as code and `*` as bold. Write mate as `Qxf7+` or `Qxf7\#`,
  and an unfinished-game marker as `\*` (or leave it out).
- Descriptive notation (`P-K4`, `N-KB3`) is not supported.

An illegal move doesn't break the document. The board stops at the last legal
position and a red box names the move and lists the legal ones.

## Parameters

Every parameter, with its values, default and the modes it applies to, is
explained in **[docs/parameters.md](docs/parameters.md)**. At a glance:

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(
  mode: "engine",       // "engine": play Stockfish; "free": write both sides;
                        // "puzzle": solve a Lichess puzzle
  side: "white",        // "white", "black" or "random" (decided by seed)
  depth: 8,             // Stockfish search depth, 1–20
  skill: none,          // Stockfish Skill Level 0–20 for a weaker opponent
  board: "print",       // "print", "walnut", "tournament", "ice" or a dictionary
  pieces: "cburnett",   // piece set (only one so far)
  coordinates: true,    // a–h and 1–8 around the board
  flip: auto,           // auto: your side at the bottom
  highlight: true,      // tint the last move's squares
  eval-bar: false,      // vertical evaluation bar left of the board
  positions: false,     // true: a linked page per position, click a move to see it
  fen: none,            // start from a FEN position instead of the initial one
  seed: auto,           // puzzle: today's date; otherwise 0. Integer or datetime.
  rating: auto,         // puzzle difficulty: auto, 1800 or (1700, 2000)
  share: true,          // Lichess/Chess.com links under the board
  layout: "play",       // "play": current board; "record": printable game
)
```

A custom board style is a dictionary with any of `light`, `dark`, `border`,
`highlight` and `check`, completed from `"print"`:

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(board: (light: rgb("#f0e9dc"), dark: rgb("#5b7c99")))
```

## Record

`layout: "record"` prints the game on A4 pages: a diagram after every move, then
the final position. It works in every mode.

![A printed game record: twelve diagrams, one per move, with captions](docs/record-moves.png)

```typst
#import "@preview/checkmate-me:0.2.0": game
#show: game.with(layout: "record", board: "tournament")

d4 c4 Nc3 Bg5 e3 Nf3
```

What each page shows and which parameters change it: [docs/record.md](docs/record.md).

## Board

`board` draws one position from a FEN string, with no game around it.

![The position after 1. e4 e5 2. Nf3 Nc6 3. Bb5 a6 on a walnut board](docs/board-walnut.png)

```typst
#import "@preview/checkmate-me:0.2.0": board
#board("r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4", board: "walnut")
```

Board styles, flipping, sizes and more: [docs/board.md](docs/board.md).

## Replaying saved games

Stockfish always gives the same reply in the same position with the same
settings, so a saved file replays identically, as long as the package version
and `depth`, `skill`, `side`, `seed` and `fen` stay the same. If you change them in the
middle of a game, Stockfish's earlier replies may change and one of your later
moves may become illegal. The error box will say so.

## Running locally

To use the package straight from this repository, without Typst Universe (to
try it before it is published, or to test your own changes), make Typst find
it as a local package:

1. Install [Typst](https://github.com/typst/typst) 0.13 or newer
   (on Windows: `winget install --id Typst.Typst`, then open a new terminal).
2. Link the repository into Typst's local packages folder, so Typst always uses
   your current files, including a rebuilt `engine.wasm`:

   ```powershell
   # Windows (a junction needs no admin rights)
   New-Item -ItemType Directory -Force "$env:APPDATA\typst\packages\local\checkmate-me" | Out-Null
   New-Item -ItemType Junction -Path "$env:APPDATA\typst\packages\local\checkmate-me\0.2.0" -Target (Get-Location)
   ```

   ```sh
   # Linux (on macOS the folder is ~/Library/Application Support/typst/packages)
   mkdir -p ~/.local/share/typst/packages/local/checkmate-me
   ln -s "$PWD" ~/.local/share/typst/packages/local/checkmate-me/0.2.0
   ```

   Run these from the repository folder. The folder name must be the
   `version` in `typst.toml`, and it must be a link, not a copy: a copied
   folder keeps the old code, so new features (puzzles, the share panel) are
   missing.
3. Import it as `@local/checkmate-me:0.2.0` from any document, as
   [`examples/game.typ`](examples/game.typ) does, and compile it; `typst watch`
   recompiles on every save:

   ```sh
   typst watch examples/game.typ --open
   ```

The other examples and the tests import `../lib.typ` directly instead, so they
need the repository as the project root:

```sh
typst watch --root . examples/free.typ --open
```

## Building the engine

The package ships a prebuilt `engine.wasm`. To rebuild it you need
[wasi-sdk](https://github.com/WebAssembly/wasi-sdk),
[wasi-stub](https://github.com/astrale-sharp/wasm-minimal-protocol) and optionally
[binaryen](https://github.com/WebAssembly/binaryen). Install them once:

1. Download the wasi-sdk release for your system from its
   [releases page](https://github.com/WebAssembly/wasi-sdk/releases) and unpack it
   into `~/tools`, so you get `~/tools/wasi-sdk-<version>-<system>/bin/clang++`.
   Do the same with a [binaryen release](https://github.com/WebAssembly/binaryen/releases)
   (`~/tools/binaryen-version_<n>/`); without it `engine.wasm` is built unoptimised.
2. Install Rust with [rustup](https://rustup.rs), then wasi-stub:

   ```sh
   cargo install --git https://github.com/astrale-sharp/wasm-minimal-protocol wasi-stub
   ```

   On Windows, if that fails with `linker link.exe not found` (Rust's default
   toolchain needs the Visual Studio C++ Build Tools), use the GNU toolchain,
   which brings its own linker:

   ```powershell
   rustup toolchain install stable-x86_64-pc-windows-gnu
   cargo +stable-x86_64-pc-windows-gnu install --git https://github.com/astrale-sharp/wasm-minimal-protocol wasi-stub
   ```

   If `cargo` is not found right after installing Rust, open a new terminal window:
   the installer only updates the PATH of new ones.

The script looks in `~/tools` and `~/.cargo/bin`; to use other places, set
`WASI_SDK`, `BINARYEN` or `WASI_STUB`. Then build and test:

```sh
git submodule update --init           # Stockfish 11 (tag sf_11)
engine/build.sh                       # or engine\build.ps1 on Windows
tests/run.sh                          # or tests\run.ps1
```

`engine/wasm.patch` makes Stockfish run single-threaded with no clock or files,
and `engine/shim.cpp` exposes `apply`, `think` and `status` to Typst.
`engine/bench.ps1` times searches by depth.

## Licence and credits

- checkmate-me is licensed under the **GNU General Public License v3.0 or later**
  (see `LICENSE`).
- [Stockfish](https://github.com/official-stockfish/Stockfish) 11 by the
  Stockfish developers, GPL-3.0-or-later. The complete source of the bundled
  engine (submodule, patch, wrapper and build script) is in this repository.
- Puzzles from the [Lichess puzzle database](https://database.lichess.org/#puzzles),
  released under CC0 (see `data/LICENSE`).
- Chess pieces by [Cburnett](https://commons.wikimedia.org/wiki/User:Cburnett),
  used under the GPL. See `pieces/LICENSE`.
