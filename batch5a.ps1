# Batch 5a (foundations: backups, performance, storage, QoL) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch5a.ps1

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

# ---- Backups (server) ----
Write-Host ">> CurseForge: FTB Backups 3 (project 1294188)" -ForegroundColor Cyan
packwiz -y cf add --addon-id 1294188
if ($LASTEXITCODE -ne 0) { $failed.Add("cf:FTB Backups 3 (1294188)") }

# ---- Server performance ----
Add-Mr lithium
Add-Mr clumps
Add-Mr neruina                  # removes a crashing entity/block instead of crash-looping the server

# ---- Client performance (client-only) ----
Add-Mr entityculling
Add-Mr immediatelyfast

# ---- Big-pack glue ----
Add-Mr almost-unified           # one copper/tin/steel across all tech mods
Add-Mr polymorph                # pick the output when two recipes collide

# ---- Storage ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/sophisticated-backpacks
Add-Cf https://www.curseforge.com/minecraft/mc-mods/sophisticated-storage

# ---- Information and inventory ----
Add-Mr jade
Add-Mr appleskin
Add-Mr mouse-tweaks
Add-Mr controlling
Add-Mr searchables

# ---- Death and crafting speed ----
Add-Mr corpse
Add-Cf https://www.curseforge.com/minecraft/mc-mods/fastworkbench
Add-Cf https://www.curseforge.com/minecraft/mc-mods/fastfurnace

# ---- Pack tooling ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/configured
Add-Cf https://www.curseforge.com/minecraft/mc-mods/default-options

packwiz refresh

# ---- Report ----
Write-Host ""
Write-Host "== Sides to check: entityculling, immediatelyfast, mouse-tweaks, controlling, searchables = client; ftb-backups = server ==" -ForegroundColor Green
Get-ChildItem mods -Filter *.pw.toml |
    Where-Object { $_.BaseName -match 'ftb-backups|entityculling|immediatelyfast|mouse-tweaks|controlling|searchables' } |
    Select-String -Pattern '^side' | ForEach-Object { "{0}: {1}" -f $_.Filename, $_.Line }
if ($failed.Count -gt 0) {
    Write-Host ""
    Write-Host "!! These did not add; check the slug or whether a NeoForge 1.21.1 build exists:" -ForegroundColor Red
    $failed | ForEach-Object { "   $_" }
}
