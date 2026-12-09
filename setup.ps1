# Batch 1 (core) setup for Ithvael, using packwiz.
# Run from this folder in PowerShell:  .\setup.ps1
# Needs packwiz.exe on your PATH: https://packwiz.infra.link/installation/

$PackName    = "Ithvael"
$PackAuthor  = "Elocrypt"
$PackVersion = "0.1.0"

if (-not (Get-Command packwiz -ErrorAction SilentlyContinue)) {
    Write-Host "packwiz was not found on PATH. Install it, then reopen PowerShell." -ForegroundColor Red
    exit 1
}

$failed = [System.Collections.Generic.List[string]]::new()

# ---- 1. Create pack.toml / index.toml (MC 1.21.1, latest NeoForge 21.1.x) ----
if (-not (Test-Path pack.toml)) {
    packwiz init --name $PackName --author $PackAuthor --version $PackVersion `
        --mc-version 1.21.1 --modloader neoforge --neoforge-latest
    if ($LASTEXITCODE -ne 0) { Write-Host "packwiz init failed" -ForegroundColor Red; exit 1 }
}

# -y accepts prompts (including required dependencies) with the default answer.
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

# ---- 2. Performance (Sodium, Iris and the Flywheel compat are client-only) ----
Add-Mr modernfix
Add-Mr ferrite-core
Add-Mr sodium
Add-Mr iris
Add-Mr iris-flw-compat          # Iris & Oculus Flywheel Compat (Create + shaders)

# ---- 3. Scripting and progression gating ----
Add-Mr kubejs
Add-Mr astages

# ---- 4. Quests and teams (FTB mods live on CurseForge) ----
Add-Cf https://www.curseforge.com/minecraft/mc-mods/ftb-library-forge
Add-Cf https://www.curseforge.com/minecraft/mc-mods/ftb-teams-forge
Add-Cf https://www.curseforge.com/minecraft/mc-mods/ftb-quests-forge

# ---- 5. Server admin ----
Add-Mr open-parties-and-claims
Add-Mr xaeros-minimap
Add-Mr xaeros-world-map
Add-Mr spark
Add-Mr Vebnzrzj                 # LuckPerms (project ID); server-only, 5.4.140 is the newest NeoForge 1.21.1 build

# ---- 6. Talents and recipe viewer ----
Add-Mr hqQqvaa4                 # Pufferfish's Skills (project ID)
Add-Mr emi                      # swap for "jei" if you prefer JEI

# ---- 7. Pin the versions we know we want (packwiz update skips pinned mods) ----
packwiz pin luckperms 2>$null
if ($LASTEXITCODE -ne 0) { Write-Host "(pin luckperms by hand: check mods\ for its file name)" -ForegroundColor Yellow }

packwiz refresh

# ---- 8. Report ----
Write-Host ""
Write-Host "== Side check (sodium, iris, iris-flw-compat should be client; luckperms server) ==" -ForegroundColor Green
Get-ChildItem mods -Filter *.pw.toml -ErrorAction SilentlyContinue |
    Select-String -Pattern '^side' |
    ForEach-Object { "{0}: {1}" -f $_.Filename, $_.Line }

if ($failed.Count -gt 0) {
    Write-Host ""
    Write-Host "!! These did not add; check the slug or whether a NeoForge 1.21.1 build exists:" -ForegroundColor Red
    $failed | ForEach-Object { "   $_" }
}
