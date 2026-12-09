#!/usr/bin/env bash
# Builds engine.wasm (Stockfish 11 + shim) as a Typst plugin.
# Needs: wasi-sdk (WASI_SDK, default ~/tools/wasi-sdk-*), wasi-stub (cargo install
# --git https://github.com/astrale-sharp/wasm-minimal-protocol wasi-stub),
# optional binaryen wasm-opt (BINARYEN, default ~/tools/binaryen-*).
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
# `|| true`: with pipefail a missing folder would otherwise exit here silently.
WASI_SDK="${WASI_SDK:-$(ls -d "$HOME"/tools/wasi-sdk-* 2>/dev/null | head -1 || true)}"
BINARYEN="${BINARYEN:-$(ls -d "$HOME"/tools/binaryen-* 2>/dev/null | head -1 || true)}"
WASI_STUB="${WASI_STUB:-$(command -v wasi-stub || echo "$HOME/.cargo/bin/wasi-stub")}"
CXX="$WASI_SDK/bin/clang++"
[[ -x "$CXX" || -x "$CXX.exe" ]] || { echo "wasi-sdk not found (see 'Building the engine' in README.md)" >&2; exit 1; }
[[ -x "$WASI_STUB" || -x "$WASI_STUB.exe" ]] || { echo "wasi-stub not found (see 'Building the engine' in README.md)" >&2; exit 1; }

sf="$here/Stockfish"
# Apply the WebAssembly patch once (idempotent).
if git -C "$sf" apply --check "$here/wasm.patch" 2>/dev/null; then
  git -C "$sf" apply "$here/wasm.patch"
elif ! git -C "$sf" apply --reverse --check "$here/wasm.patch" 2>/dev/null; then
  echo "wasm.patch neither applies nor is already applied"; exit 1
fi

obj="$root/build/obj"
mkdir -p "$obj"
FLAGS=(--target=wasm32-wasip1 -std=c++11 -O3 -fno-exceptions -DNDEBUG -DNO_PREFETCH
       -mbulk-memory -Wno-deprecated-declarations)
# IS_64BIT stays undefined on purpose: wasm32 is a 32-bit target.

srcs=("$sf"/src/*.cpp "$sf"/src/syzygy/tbprobe.cpp "$here/shim.cpp")
pids=()
objs=()
for s in "${srcs[@]}"; do
  [[ "$(basename "$s")" == "main.cpp" ]] && continue
  o="$obj/$(basename "$s" .cpp).o"
  objs+=("$o")
  if [[ ! -f "$o" || "$s" -nt "$o" || "$here/wasm.patch" -nt "$o" || "$0" -nt "$o" ]]; then
    "$CXX" "${FLAGS[@]}" -c "$s" -o "$o" &
    pids+=($!)
  fi
done
for p in "${pids[@]}"; do wait "$p"; done

raw="$root/build/engine.raw.wasm"
"$CXX" "${FLAGS[@]}" -mexec-model=reactor "${objs[@]}" -o "$raw" \
  -Wl,-z,stack-size=8388608 -Wl,--strip-all

stub="$root/build/engine.stub.wasm"
"$WASI_STUB" "$raw" -o "$stub" >/dev/null

out="$root/engine.wasm"
if [[ -x "$BINARYEN/bin/wasm-opt" || -x "$BINARYEN/bin/wasm-opt.exe" ]]; then
  "$BINARYEN/bin/wasm-opt" -O3 --enable-bulk-memory --enable-sign-ext \
    --enable-nontrapping-float-to-int --enable-mutable-globals "$stub" -o "$out"
else
  cp "$stub" "$out"
fi
echo "engine.wasm: $(wc -c < "$out") bytes"
