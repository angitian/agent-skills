# Devin Skills + Rules sync - Windows
# Copies skills/ to Devin's global skills folder and rules/ to the global rules folder.
$ErrorActionPreference = "Stop"

$src = Join-Path $PSScriptRoot "skills"
$dest = Join-Path $env:APPDATA "devin\skills"

if (-not (Test-Path $src)) { Write-Error "skills/ not found - run from the devin-skills repo"; exit 1 }

New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item (Join-Path $src "*") $dest -Recurse -Force

Write-Host "`nSynced skills -> $dest"
Get-ChildItem $dest -Directory | ForEach-Object { Write-Host "  - $($_.Name)" }

# Rules -> %APPDATA%\devin\rules (global rules dir, supports trigger frontmatter)
$rulesSrc = Join-Path $PSScriptRoot "rules"
if (Test-Path $rulesSrc) {
    $rulesDest = Join-Path $env:APPDATA "devin\rules"
    New-Item -ItemType Directory -Force -Path $rulesDest | Out-Null
    Copy-Item (Join-Path $rulesSrc "*") $rulesDest -Force

    Write-Host "`nSynced rules -> $rulesDest"
    Get-ChildItem $rulesDest -File | ForEach-Object { Write-Host "  - $($_.Name)" }
}

Write-Host "`nRestart your Devin session to pick up new skills/rules."