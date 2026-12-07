# Windows wrapper: runs engine/build.sh with Git Bash.
$bash = (Get-Command bash -ErrorAction SilentlyContinue).Source
if (-not $bash) { $bash = "C:\Program Files\Git\bin\bash.exe" }
& $bash (Join-Path $PSScriptRoot "build.sh") @args
exit $LASTEXITCODE
