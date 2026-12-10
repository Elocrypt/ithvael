# Batch 8 (gear, loot, RPG and pack tooling) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch8.ps1
# Any line that fails is listed at the end: usually a wrong slug or no NeoForge 1.21.1 build. Paste the list to Claude.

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
function Add-Cf([string]$Url) {
    Write-Host ">> CurseForge: $Url" -ForegroundColor Cyan
    packwiz -y cf add $Url
    if ($LASTEXITCODE -ne 0) { $failed.Add("cf:$Url") }
}
# ---- Weapons and gear ----
Add-Mr simply-swords
Add-Mr artifacts
Add-Cf https://www.curseforge.com/minecraft/mc-mods/relics-mod   # leveling relics: fits the RPG loop
Add-Mr advanced-netherite
Add-Mr combat-roll                     # dodge roll, RPG Series family

# ---- Ars Nouveau addons ----
Add-Mr ars-additions
Add-Mr too-many-glyphs
Add-Mr ars-energistique                # Ars <-> AE2

# ---- Pack tooling (for the design phase) ----
Add-Mr lootjs                          # edit loot tables from KubeJS
Add-Mr item-obliterator                # hide/disable items cleanly
Add-Mr crash-assistant                 # friendlier crash screen for friends

packwiz refresh

# ---- Report ----
Write-Host ""
Write-Host "== Added in this batch ==" -ForegroundColor Green
git status --short mods | ForEach-Object { $_ }
if ($failed.Count -gt 0) {
    Write-Host ""
    Write-Host "!! These did not add; check the slug or whether a NeoForge 1.21.1 build exists:" -ForegroundColor Red
    $failed | ForEach-Object { "   $_" }
}
