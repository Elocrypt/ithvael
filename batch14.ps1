# Batch 14 (config pass 1: spawns and entity caps) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch14.ps1
# Claude already wrote the config + kubejs files into the repo; this adds In Control and refreshes.

if (-not (Get-Command packwiz -ErrorAction SilentlyContinue)) {
    Write-Host "packwiz was not found on PATH." -ForegroundColor Red
    exit 1
}

Write-Host ">> Modrinth: in-control" -ForegroundColor Cyan
packwiz -y mr add in-control          # expect: In Control! (McJty), incontrol-1.21-10.2.x
if ($LASTEXITCODE -ne 0) { Write-Host "!! in-control did not add" -ForegroundColor Red }

packwiz refresh

Write-Host ""
Write-Host "== Changes in this batch ==" -ForegroundColor Green
git status --short
Write-Host ""
Write-Host "Check: exactly one new mods/in-control.pw.toml, no '??' duplicates (applied-energistics-2 etc.)." -ForegroundColor Yellow
