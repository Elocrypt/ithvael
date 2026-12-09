# Batch 2 (combat and magic) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch2.ps1
# Adds mods only; required dependencies are accepted automatically (-y).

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

# ---- Martial and hybrid classes (Spell Engine + RPG Series, no Wizards) ----
Add-Mr spell-engine
Add-Mr paladins-and-priests
Add-Mr rogues-and-warriors
Add-Mr archers
Add-Mr better-combat            # RPG Series weapons are built around Better Combat's attack animations

# ---- Caster combat ----
Add-Mr irons-spells-n-spellbooks
Add-Cf https://www.curseforge.com/minecraft/mc-mods/irons-spellbooks-tweaks

# ---- Build-your-own magic ----
Add-Mr ars-nouveau

# ---- Loot and affixes (Apotheosis lives on CurseForge) ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/apotheosis

packwiz refresh

# ---- Report ----
Write-Host ""
Write-Host "== Added in this batch (check sides: all should be 'both') ==" -ForegroundColor Green
git status --short mods | ForEach-Object { $_ }
if ($failed.Count -gt 0) {
    Write-Host ""
    Write-Host "!! These did not add; check the slug or whether a NeoForge 1.21.1 build exists:" -ForegroundColor Red
    $failed | ForEach-Object { "   $_" }
}
