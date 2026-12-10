# Batch 11 (server and community: commands, grief logging, economy, gateways, professions, Discord) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch11.ps1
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
# Server and community batch. Some of these are server-only; the side fix at the end handles that
# while keeping LF line endings (so GitHub and packwiz hashes match).

function Set-Side([string]$Pattern, [string]$Side) {
    Get-ChildItem mods -Filter "*$Pattern*.pw.toml" | ForEach-Object {
        $t = [IO.File]::ReadAllText($_.FullName) -replace 'side = "\w+"', "side = `"$Side`""
        [IO.File]::WriteAllText($_.FullName, $t)
        Write-Host ("   {0} -> {1}" -f $_.Name, $Side)
    }
}

# ---- Server commands ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/ftb-essentials             # /home, /tpa, /back, /warp, /rtp, kits

# ---- Grief logging ----
Add-Mr coreprotectneo                  # block, container, inventory logging + rollback (server only)

# ---- Economy ----
Add-Mr lightmans-currency              # coins, wallets, ATMs, player shops

# ---- Repeatable endgame ----
Add-Mr gateways-to-eternity            # wave-fight portals

# ---- Professions (Pufferfish's Skills is already in) ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/puffish-attributes          # attribute rewards for skill nodes
Add-Cf https://www.curseforge.com/minecraft/mc-mods/pufferfishs-unofficial-additions      # fishing XP, Iron's spell-cast XP, more sources
Add-Cf https://www.curseforge.com/minecraft/mc-mods/pufferfishs-skills-configuration-expanded   # team/server XP pools, FTB Quests tasks and rewards

# ---- Discord (try Discord Integration first; if it fails, uncomment the fallback) ----
Add-Mr dcintegration
# Add-Cf https://www.curseforge.com/minecraft/mc-mods/discordbridge

Write-Host ""
Write-Host "== Setting server-only sides ==" -ForegroundColor Green
Set-Side "coreprotect" "server"
Set-Side "dcintegration" "server"
Set-Side "discordbridge" "server"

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
