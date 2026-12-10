# Batch 7 (creatures and bosses) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch7.ps1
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
# Pure horror mobs are saved for the theme pass; these are the general bestiary.

# ---- Bosses and tough mobs ----
Add-Mr mowzies-mobs                    # Ferrous Wroughtnaut, Frostmaw, Umvuthi and more
Add-Mr mutant-monsters
Add-Mr aquamirae                       # ice-sea bosses and gear
Add-Mr bosses-of-mass-destruction-forge   # Cerbon's NeoForge port: Night Lich, Obsidilith, Gauntlet, Void Blossom (needs CerbonsAPI)
Add-Mr bossesrise                      # souls-like bosses (Dragon Tower, Sandworm...)

# ---- Wildlife and variety ----
Add-Mr friends-and-foes-forge          # mob-vote mobs
Add-Mr naturalist
Add-Mr mobs-of-mythology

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
