# Batch 13 (compatibility: claims, Apotheosis bridges, attributes, tech, EMI, Jade) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch13.ps1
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

# ---- Spells and claims ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/spell-engine-x-open-parties-and-claims   # no spell friendly-fire within parties

# ---- Apotheosis bridges ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/apotheosis-x-irons-spellbooks-compat     # affixed staffs/spellbooks, school gems
Add-Cf https://www.curseforge.com/minecraft/mc-mods/apothic-category-compat                  # Cataclysm/Twilight etc. gear can roll affixes
Add-Mr attributefix                                  # lifts vanilla attribute caps (test with Apothic Attributes)

# ---- Tech bridges ----
Add-CfSearch "Applied Create"                       # expect: Applied Create (loliball), AE2 <-> Create
Add-CfSearch "Mekanism x Better Combat compat"      # expect: Mekanism x Better Combat compat

# ---- EMI ----
Add-Mr emi-loot
Add-CfSearch "EMI Ores"                             # expect: EMI Ores (Abbie34)
Add-CfSearch "EMI Enchanting"                       # expect: EMI Enchanting (fzzyhmstrs)
Add-CfSearch "EMI Extra Integrations"               # expect: EMI Extra Integrations (Kneelawk)

# ---- Jade ----
Add-CfSearch "Jade Addons"                          # expect: Jade Addons (Neo/Forge) (Snownee)
Add-CfSearch "Sophisticated Backpacks Jade Compatibility"   # expect: Sophisticated Backpacks / Jade | Compatibility
Add-CfSearch "AE2 Jade Tooltip Fix"                 # expect: AE2 Jade Tooltip Fix

# ---- Loot Integrations add-ons (better loot in modded structures; server-side) ----
Add-CfSearch "Loot Integrations: Integrated Dungeons, Villages & Strongholds & Cataclysm"
Add-CfSearch "Loot Integrations: L_Ender's Cataclysm"
Add-CfSearch "Loot Integrations: When Dungeons Arise & Co"
Add-CfSearch "Loot Integrations: Dungeons and Taverns"
Add-CfSearch "Yung Structures Addon for Loot Integrations"
Add-CfSearch "Loot Integrations: Moog's Voyager, Soaring, End & Nether Structures"
Add-CfSearch "Loot Integrations: Towns and Towers"
Add-CfSearch "Loot Integrations: Structory & Towers"
Add-CfSearch "Loot Integrations: Born in Chaos"
Add-CfSearch "Twilight Lootr"                       # expect: Twilight Lootr - Twilight Forest & Lootr Integration (Noobanidus)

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
