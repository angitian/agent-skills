# Devin Skills sync — Windows
# Copy ทุกสกิลใน skills/ ไปยัง global skills ของ Devin Desktop
$ErrorActionPreference = "Stop"

$src = Join-Path $PSScriptRoot "skills"
$dest = Join-Path $env:APPDATA "devin\skills"

if (-not (Test-Path $src)) { Write-Error "ไม่พบโฟลเดอร์ skills/ — รันจาก repo devin-skills เท่านั้น"; exit 1 }

New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item (Join-Path $src "*") $dest -Recurse -Force

Write-Host "`nSynced skills -> $dest"
Get-ChildItem $dest -Directory | ForEach-Object { Write-Host "  - $($_.Name)" }
Write-Host "`nRestart Devin session เพื่อให้เห็นสกิลใหม่"