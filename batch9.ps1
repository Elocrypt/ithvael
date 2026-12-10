# Batch 9 (tech and magic depth) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch9.ps1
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
# ---- Magic ----
Add-Mr botania
Add-Mr occultism                       # summoning spirits and demons; fits the horror theme

# ---- Industrial stage ----
Add-Mr immersive-engineering           # multiblocks: the bridge between Create and Mekanism

# ---- AE2 addons ----
Add-Mr extendedae
Add-Mr mega-cells
Add-Mr ae2wtlib                        # wireless terminals
Add-Mr applied-mekanistics
Add-Mr applied-botanics-addon

# ---- Create addons ----
Add-Mr create-connected
Add-Mr copycats
Add-Mr create-new-age
Add-Mr create-enchantment-industry
Add-Mr slice-and-dice                  # Create <-> Farmer's Delight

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
