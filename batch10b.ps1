# Batch 10b (client polish: animations, sound, UI) for Ithvael, using packwiz.
# Run from the pack repo in PowerShell:  .\batch10b.ps1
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
# Everything here is client-side. Shown in the side check at the end.

# ---- Animation and visuals ----
Add-Mr entity-model-features
Add-Mr entitytexturefeatures
Add-Mr not-enough-animations
Add-Mr skin-layers-3d
Add-Mr falling-leaves
Add-Mr visuality

# ---- Sound (also sets up the horror pass) ----
Add-Mr sound-physics-remastered
Add-Mr ambientsounds

# ---- UI ----
Add-Mr legendary-tooltips
Add-Mr better-advancements
Add-Mr pick-up-notifier
Add-Mr chat-heads
Add-Mr fancymenu                       # custom title screen (Ithvael branding later)
Add-Mr drippy-loading-screen
Add-Mr cherished-worlds

packwiz refresh

# ---- Report ----
Write-Host ""
Write-Host "== Added in this batch ==" -ForegroundColor Green
git status --short mods | ForEach-Object { $_ }
Write-Host ""
Write-Host "== Side check: everything in this batch should say client ==" -ForegroundColor Green
Get-ChildItem mods -Filter *.pw.toml |
    Where-Object { $_.BaseName -match 'entity-model|entitytexture|not-enough-anim|skin-layers|falling-leaves|visuality|sound-physics|ambientsounds|legendary|better-advancements|pick-up|chat-heads|fancymenu|drippy|cherished' } |
    Select-String -Pattern '^side' | ForEach-Object { "{0}: {1}" -f $_.Filename, $_.Line }
if ($failed.Count -gt 0) {
    Write-Host ""
    Write-Host "!! These did not add; check the slug or whether a NeoForge 1.21.1 build exists:" -ForegroundColor Red
    $failed | ForEach-Object { "   $_" }
}
