# Devin Skills sync - Windows
# Copies every skill in skills/ to Devin Desktop's global skills folder.
$ErrorActionPreference = "Stop"

$src = Join-Path $PSScriptRoot "skills"
$dest = Join-Path $env:APPDATA "devin\skills"

if (-not (Test-Path $src)) { Write-Error "skills/ not found - run from the devin-skills repo"; exit 1 }

New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item (Join-Path $src "*") $dest -Recurse -Force

Write-Host "`nSynced skills -> $dest"
Get-ChildItem $dest -Directory | ForEach-Object { Write-Host "  - $($_.Name)" }
Write-Host "`nRestart your Devin session to pick up new skills."