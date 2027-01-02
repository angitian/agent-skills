# Devin Skills + Rules sync - Windows
# Copies skills/ to Devin's global skills folder and rules/ to the global rules folder.
$ErrorActionPreference = "Stop"

$src = Join-Path $PSScriptRoot "skills"
$dest = Join-Path $env:APPDATA "devin\skills"

if (-not (Test-Path $src)) { Write-Error "skills/ not found - run from the devin-skills repo"; exit 1 }

New-Item -ItemType Directory -Force -Path $dest | Out-Null

# Copy each skill folder, skipping dev-only "evals" folders so eval artifacts
# never reach the runtime skills dir (%APPDATA%\devin\skills).
Get-ChildItem $src -Directory | ForEach-Object {
    $skillDir = Join-Path $dest $_.Name
    New-Item -ItemType Directory -Force -Path $skillDir | Out-Null
    Get-ChildItem $_.FullName | Where-Object { $_.Name -ne 'evals' } |
        Copy-Item -Destination $skillDir -Recurse -Force
}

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