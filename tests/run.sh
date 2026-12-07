#!/usr/bin/env bash
# Test runner: compiles tests/*.typ (must succeed) and tests/fail/*.typ
# (must fail with the text after "// expect: " on the first line in stderr).
# Usage: tests/run.sh [filter]   (run from anywhere)
set -u
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
out="$root/build/tests"
mkdir -p "$out"
filter="${1:-}"
pass=0; fail=0

for f in tests/*.typ; do
  [[ -n "$filter" && "$f" != *"$filter"* ]] && continue
  name="$(basename "$f" .typ)"
  if err="$(typst compile --root . "$f" "$out/$name.pdf" 2>&1)"; then
    echo "PASS $f"; pass=$((pass+1))
  else
    echo "FAIL $f"; echo "$err" | sed 's/^/    /' | head -20; fail=$((fail+1))
  fi
done

for f in tests/fail/*.typ; do
  [[ -e "$f" ]] || continue
  [[ -n "$filter" && "$f" != *"$filter"* ]] && continue
  name="$(basename "$f" .typ)"
  expect="$(head -1 "$f" | sed -n 's#^// expect: ##p' | tr -d '\r')"
  if err="$(typst compile --root . "$f" "$out/fail-$name.pdf" 2>&1)"; then
    echo "FAIL $f (compiled, expected an error containing: $expect)"; fail=$((fail+1))
  elif [[ "$err" == *"$expect"* ]]; then
    echo "PASS $f"; pass=$((pass+1))
  else
    echo "FAIL $f (wrong error; expected: $expect)"; echo "$err" | sed 's/^/    /' | head -20; fail=$((fail+1))
  fi
done

echo "$pass passed, $fail failed"
[[ $fail -eq 0 ]]
