# Times one Stockfish search per (position, depth) through `typst compile`.
# Usage: engine/bench.ps1 [-MaxDepth 12]
param([int]$MaxDepth = 12)
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
New-Item -ItemType Directory -Force build | Out-Null
$fens = [ordered]@{
  "start"     = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
  "ruy-lopez" = "r1bqkbnr/1ppp1ppp/p1n5/1B2p3/4P3/5N2/PPPP1PPP/RNBQK2R w KQkq - 0 4"
  "kiwipete"  = "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1"
}
# Baseline: compile cost without a search (plugin load + init).
$base = (Measure-Command { typst compile --root . spike/think.typ build/bench.pdf --input depth=1 | Out-Null }).TotalSeconds
"baseline (depth 1, start): {0:N2} s" -f $base
"{0,-10} {1,5} {2,8}  {3}" -f "position", "depth", "seconds", "bestmove"
foreach ($name in $fens.Keys) {
  for ($d = 1; $d -le $MaxDepth; $d++) {
    $t = (Measure-Command {
      typst compile --root . spike/think.typ build/bench.pdf --input "depth=$d" --input "fen=$($fens[$name])" | Out-Null
    }).TotalSeconds
    "{0,-10} {1,5} {2,8:N2}" -f $name, $d, $t
    if ($t -gt 20) { "  (stopping this position: over 20 s)"; break }
  }
}
"engine.wasm size: {0} bytes" -f (Get-Item engine.wasm).Length
Pop-Location
