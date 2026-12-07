# checkmate-me

Play chess against **Stockfish** inside your Typst document. Type your move,
recompile, and Stockfish answers on the page.

![A game in progress: board, scoresheet and evaluation bar](docs/screenshot-play.png)

```typst
#import "@preview/checkmate-me:0.1.0": game
#show: game

e4
```

Stockfish 11 runs as a WebAssembly plugin compiled into the package, so it works
everywhere Typst runs (CLI, typst.app web editor) with nothing else to install.

## How to play

1. Write your moves in the body, after the `#show` line, separated by spaces.
   Only **your** moves: Stockfish's replies are worked out on every compile.
2. Recompile. The page shows the board, the scoresheet and the status line
   (`Stockfish played Nc6. Your move.`).
3. Add your next move at the end and recompile again.

Play with `typst watch game.typ` (or the web editor's live preview): Typst then
remembers Stockfish's earlier replies and only searches the newest one.

**Compiling from scratch is slower.** A fresh `typst compile`, reopening a project
in the web editor, or the first compile after an upgrade searches every engine
move again, which can take a minute for a long game.

## Writing moves

- Standard notation: `e4 Nf3 Bb5 O-O exd5 e8=Q Rad1 R1a3`.
- Coordinates also work: `e2e4 g1f3 e7e8q`.
- Move numbers, `{comments}` and results are ignored: `1. e4 2. Nf3 {main line} 1-0`.
  Numbered lines (`1. e4`) are fine too.
- `+`, `!` and `?` may be added or left out.
- Typst markup reads `#` as code and `*` as bold. Write mate as `Qxf7+` or `Qxf7\#`,
  and an unfinished-game marker as `\*` (or leave it out).

An illegal move doesn't break the document. The board stops at the last legal
position and a red box names the move and lists the legal ones.

## Parameters

```typst
#show: game.with(
  side: "white",        // "white", "black" or "random" (decided by seed)
  depth: 8,             // Stockfish search depth, 1–20
  skill: none,          // Stockfish Skill Level 0–20 for a weaker opponent
  board: "print",       // "print", "walnut", "tournament", "ice" or a dictionary
  pieces: "cburnett",   // piece set (only one so far)
  coordinates: true,    // a–h and 1–8 around the board
  flip: auto,           // auto: your side at the bottom
  highlight: true,      // tint the last move's squares
  eval-bar: false,      // show Stockfish's evaluation
  fen: none,            // start from a FEN position instead of the initial one
  seed: 0,              // seed for side: "random"
  layout: "play",       // "play": current board; "record": printable game
)
```

A custom board style is a dictionary with any of `light`, `dark`, `border`,
`highlight` and `check`, completed from `"print"`:

```typst
#show: game.with(board: (light: rgb("#f0e9dc"), dark: rgb("#5b7c99")))
```

`layout: "record"` prints a diagram after every move and the final position:

![A printed game record with a diagram after each move](docs/screenshot-record.png)

There is also a standalone diagram:

```typst
#import "@preview/checkmate-me:0.1.0": board
#board("r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4", board: "walnut")
```

## Replaying saved games

Stockfish always gives the same reply in the same position with the same
settings, so a saved file replays identically, as long as the package version
and `depth`, `skill`, `side` and `fen` stay the same. If you change them in the
middle of a game, Stockfish's earlier replies may change and one of your later
moves may become illegal. The error box will say so.

## Building the engine

The package ships a prebuilt `engine.wasm`. To rebuild it you need
[wasi-sdk](https://github.com/WebAssembly/wasi-sdk),
[wasi-stub](https://github.com/astrale-sharp/wasm-minimal-protocol) and optionally
[binaryen](https://github.com/WebAssembly/binaryen):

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
- Chess pieces by [Cburnett](https://commons.wikimedia.org/wiki/User:Cburnett),
  used under the GPL. See `pieces/LICENSE`.
