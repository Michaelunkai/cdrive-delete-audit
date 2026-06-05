[CmdletBinding()]
param()

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$ScriptPath = Join-Path $ProjectRoot 'Invoke-CDriveDeleteAudit.ps1'
$EsPath = Join-Path $ProjectRoot 'bin\es.exe'
$EsZipPath = Join-Path $ProjectRoot 'bin\es.zip'
$OutputRoot = Join-Path $ProjectRoot 'test-output'

if (-not (Test-Path -LiteralPath $ScriptPath)) {
  throw "Missing script: $ScriptPath"
}
if (-not (Test-Path -LiteralPath $EsPath)) {
  throw "Missing Everything CLI: $EsPath"
}
if (-not (Test-Path -LiteralPath $EsZipPath)) {
  throw "Missing Everything CLI archive: $EsZipPath"
}

$tokens = $null
$errors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile($ScriptPath, [ref]$tokens, [ref]$errors)
if ($errors.Count -gt 0) {
  $message = ($errors | ForEach-Object { $_.Message }) -join '; '
  throw "PowerShell parse failed: $message"
}

New-Item -ItemType Directory -Force -Path $OutputRoot | Out-Null

$powerShellExe = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
& $powerShellExe -NoProfile -ExecutionPolicy Bypass -File $ScriptPath -Top 1 -OutputRoot $OutputRoot -NoColor
$exitCode = $LASTEXITCODE
if ($exitCode -ne 0 -and $exitCode -ne 2) {
  throw "Read-only smoke audit failed with exit code $exitCode"
}

$latestRun = Get-ChildItem -LiteralPath $OutputRoot -Directory |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1
if (-not $latestRun) {
  throw "Smoke audit did not create an output run under $OutputRoot"
}

foreach ($name in 'top-delete-candidates.csv','top-delete-candidates.json','top-delete-candidates.txt','force-delete-listed-files-one-liner.txt') {
  $path = Join-Path $latestRun.FullName $name
  if (-not (Test-Path -LiteralPath $path)) {
    throw "Smoke audit missing expected output: $path"
  }
}

Write-Host "PASS CDriveDeleteAudit verification. Output=$($latestRun.FullName) ExitCode=$exitCode"
