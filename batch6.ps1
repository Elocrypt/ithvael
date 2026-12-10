# Batch 6 (world: structures, Nether and End overhauls, new dimension) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch6.ps1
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
# Worldgen batch: must be in before the final world is created.

# ---- Structures ----
Add-Mr moogs-voyager-structures       # MVS: overworld structures
Add-Mr moogs-end-structures           # MES
Add-Mr moogs-nether-structures        # MNS
Add-Mr moogs-soaring-structures       # MSS: sky structures
Add-Mr towns-and-towers
Add-Mr explorify
Add-Mr dungeons-and-taverns
Add-Mr integrated-villages
Add-Mr integrated-stronghold
Add-Mr integrated-dungeons-and-structures
Add-Mr structory
Add-Mr structory-towers
Add-Mr yungs-bridges
Add-Mr yungs-extras
Add-Mr yungs-better-end-island

# ---- Nether and End overhauls ----
# BetterNether / BetterEnd: New Dawn (MIT, maintained by Raijin). Pulls in BCLib, WunderLib and WorldWeaver: New Dawn.
# Don't also add Incendium or Nullscape: two overhauls fighting over the same dimension.
Add-Mr betternether-neoforge
Add-Mr betterend-neoforge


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
