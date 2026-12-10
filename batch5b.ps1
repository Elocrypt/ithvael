# Batch 5b (content: space, food, tech/magic links, RPG gear, travel, structures) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch5b.ps1
# Structure mods only appear in NEW chunks; a fresh world comes once the mod list is final.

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

# ---- Space endgame ----
Add-Mr ad-astra
Add-Cf https://www.curseforge.com/minecraft/mc-mods/ad-astra-planets

# ---- Food ----
Add-Mr farmers-delight

# ---- Tech links ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/mekanism-tools
Add-Mr createaddition           # Create Crafts & Additions: Create <-> FE power
Add-Mr create-steam-n-rails

# ---- Magic links ----
Add-Mr ars-elemental
Add-Mr ars-creo                 # Ars <-> Create

# ---- RPG gear ----
Add-Mr jewelry                  # RPG Series rings and necklaces

# ---- Tree felling ----
Add-Mr fallingtree              # whole-tree chopping; tune durability cost and size limit in its config

# ---- Travel and exploration ----
Add-Mr waystones
Add-Mr explorers-compass
Add-Mr natures-compass

# ---- Multiplayer ----
Add-Mr lootr                    # per-player loot chests
Add-Mr simple-voice-chat        # needs a second playit tunnel (UDP 24454)

# ---- Structures ----
Add-Mr yungs-better-desert-temples
Add-Mr yungs-better-jungle-temples
Add-Mr yungs-better-nether-fortresses
Add-Mr yungs-better-witch-huts
Add-Mr yungs-better-ocean-monuments
Add-Mr when-dungeons-arise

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
