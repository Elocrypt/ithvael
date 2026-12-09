# Batch 4 (world) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch4.ps1
# Worldgen only affects NEW chunks. Plan on a fresh world (or new areas) after this batch.

if (-not (Get-Command packwiz -ErrorAction SilentlyContinue)) {
    Write-Host "packwiz was not found on PATH." -ForegroundColor Red
    exit 1
}

$failed = [System.Collections.Generic.List[string]]::new()
function Add-Mr([string]$Mod) {
    Write-Host ">> Modrinth: $Mod" -ForegroundColor Cyan
    packwiz -y mr add $Mod
    if ($LASTEXITCODE -ne 0) { $failed.Add("mr:$Mod") }
}

# ---- Bosses ----
Add-Mr l_enders-cataclysm

# ---- Terrain (Tectonic shapes the land, Terralith adds biomes; they are built to work together) ----
Add-Mr terralith
Add-Mr tectonic

# ---- Better vanilla structures ----
Add-Mr yungs-better-dungeons
Add-Mr yungs-better-mineshafts
Add-Mr yungs-better-strongholds

# ---- Dimensions ----
Add-Mr the-twilight-forest
Add-Mr aether

# ---- World pre-generation (server-only) ----
Add-Mr chunky

packwiz refresh

# ---- Report ----
Write-Host ""
Write-Host "== Added in this batch (chunky should be 'server') ==" -ForegroundColor Green
git status --short mods | ForEach-Object { $_ }
if ($failed.Count -gt 0) {
    Write-Host ""
    Write-Host "!! These did not add; check the slug or whether a NeoForge 1.21.1 build exists:" -ForegroundColor Red
    $failed | ForEach-Object { "   $_" }
}
