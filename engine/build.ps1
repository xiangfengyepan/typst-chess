# Windows wrapper: runs engine/build.sh with Git Bash.
# Not `bash` from PATH: on Windows that is often WSL's, which mangles Windows paths.
$bash = Join-Path (Split-Path (Split-Path (Get-Command git).Source)) "bin\bash.exe"
& $bash (Join-Path $PSScriptRoot "build.sh") @args
exit $LASTEXITCODE
