# Test runner: compiles tests/*.typ (must succeed) and tests/fail/*.typ
# (must fail with the text after "// expect: " on the first line in stderr).
# Usage: tests/run.ps1 [filter]
param([string]$Filter = "")
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
$out = Join-Path $root "build/tests"
New-Item -ItemType Directory -Force $out | Out-Null
$pass = 0; $fail = 0

foreach ($f in Get-ChildItem tests/*.typ) {
  $rel = "tests/$($f.Name)"
  if ($Filter -and -not $rel.Contains($Filter)) { continue }
  $err = & typst compile --root . $rel (Join-Path $out "$($f.BaseName).pdf") 2>&1 | Out-String
  if ($LASTEXITCODE -eq 0) { "PASS $rel"; $pass++ }
  else { "FAIL $rel"; ($err -split "`n" | Select-Object -First 20) | ForEach-Object { "    $_" }; $fail++ }
}

foreach ($f in Get-ChildItem tests/fail/*.typ -ErrorAction SilentlyContinue) {
  $rel = "tests/fail/$($f.Name)"
  if ($Filter -and -not $rel.Contains($Filter)) { continue }
  $first = (Get-Content $f.FullName -TotalCount 1)
  $expect = $first -replace '^// expect: ', ''
  $err = & typst compile --root . $rel (Join-Path $out "fail-$($f.BaseName).pdf") 2>&1 | Out-String
  if ($LASTEXITCODE -eq 0) { "FAIL $rel (compiled, expected an error containing: $expect)"; $fail++ }
  elseif ($err.Contains($expect)) { "PASS $rel"; $pass++ }
  else { "FAIL $rel (wrong error; expected: $expect)"; ($err -split "`n" | Select-Object -First 20) | ForEach-Object { "    $_" }; $fail++ }
}

"$pass passed, $fail failed"
Pop-Location
if ($fail -gt 0) { exit 1 }
exit 0
