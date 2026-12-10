# Batch 12 (horror theme, Vampirism, Chronomancy, Monsters & Spellbooks, Witcher) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch12.ps1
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

function Set-Side([string]$Pattern, [string]$Side) {
    Get-ChildItem mods -Filter "*$Pattern*.pw.toml" | ForEach-Object {
        $t = [IO.File]::ReadAllText($_.FullName) -replace 'side = "\w+"', "side = `"$Side`""
        [IO.File]::WriteAllText($_.FullName, $t)
        Write-Host ("   {0} -> {1}" -f $_.Name, $Side)
    }
}
# Name searches: CHECK the "successfully added" name matches what the comment says.
function Add-CfSearch([string]$Query) {
    Write-Host ">> CurseForge search: $Query" -ForegroundColor Yellow
    packwiz -y cf add $Query
    if ($LASTEXITCODE -ne 0) { $failed.Add("cfsearch:$Query") }
}

# ---- Darkness (client-side) ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/pbd-pitch-black-darkness      # moon-phase darkness, works with shaders

# ---- Blood moons ----
Add-Mr enhanced-celestials                # blood / blue / harvest moons
Add-Cf https://www.curseforge.com/minecraft/mc-mods/destructive-moon              # Blood Zombies that hunt you during blood moons

# ---- Sanity (TRIAL: tune soft, cut it if it feels like a chore) ----
packwiz -y cf add --addon-id 1642542      # Sanity: Descent Into Madness (Resync)
if ($LASTEXITCODE -ne 0) { $failed.Add("cf:1642542 Sanity Resync") }

# ---- Places to fear ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/deeperdarker                  # Deeper and Darker: the Otherside dimension

# ---- Monsters ----
Add-Mr borninchaos                        # Born in Chaos
Add-Mr the-graveyard                      # The Graveyard

# ---- Vampirism ----
Add-Mr vampirism
Add-Mr vampirism-integrations
Add-Mr vampires-delight                   # Vampirism x Farmer's Delight (beta)

# ---- Magic and classes ----
Add-CfSearch "Iron's Spells 'n Spellbooks: Chronomancy"   # expect: ...Chronomancy (time school)
Add-CfSearch "Monsters & Spellbooks"                      # expect: Monsters & Spellbooks (RedTablos)
Add-CfSearch "Witcher (RPG Series Plus)"                  # expect: Witcher (RPG Series Plus) (Fichteee)

Write-Host ""
Write-Host "== Setting client-only sides ==" -ForegroundColor Green
Set-Side "pbd" "client"
Set-Side "pitch-black" "client"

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
