#!/usr/bin/env bash
# Batch 1 (core) setup for the modpack, using packwiz.
# Run from the root of your cloned repo (Git Bash works on Windows).
# Needs packwiz on your PATH: https://packwiz.infra.link/installation/

PACK_NAME="Ithvael"
PACK_AUTHOR="Elocrypt"
PACK_VERSION="0.1.0"

failed=()

# ---- 1. Create pack.toml / index.toml (MC 1.21.1, latest NeoForge 21.1.x) ----
if [ ! -f pack.toml ]; then
  packwiz init \
    --name "$PACK_NAME" \
    --author "$PACK_AUTHOR" \
    --version "$PACK_VERSION" \
    --mc-version 1.21.1 \
    --modloader neoforge \
    --neoforge-latest || { echo "packwiz init failed"; exit 1; }
fi

# -y accepts prompts (including required dependencies) with the default answer.
add_mr() { echo ">> Modrinth: $1"; packwiz -y mr add "$1" || failed+=("mr:$1"); }
add_cf() { echo ">> CurseForge: $1"; packwiz -y cf add "$1" || failed+=("cf:$1"); }

# ---- 2. Performance (Sodium, Iris and the Flywheel compat are client-only) ----
add_mr modernfix
add_mr ferrite-core
add_mr sodium
add_mr iris
add_mr iris-flw-compat          # Iris & Oculus Flywheel Compat (Create + shaders)

# ---- 3. Scripting and progression gating ----
add_mr kubejs
add_mr astages

# ---- 4. Quests and teams (FTB mods live on CurseForge) ----
add_cf https://www.curseforge.com/minecraft/mc-mods/ftb-library-forge
add_cf https://www.curseforge.com/minecraft/mc-mods/ftb-teams-forge
add_cf https://www.curseforge.com/minecraft/mc-mods/ftb-quests-forge

# ---- 5. Server admin ----
add_mr open-parties-and-claims
add_mr xaeros-minimap
add_mr xaeros-world-map
add_mr spark
add_mr Vebnzrzj                 # LuckPerms (project ID); server-only, 5.4.140 is the newest NeoForge 1.21.1 build

# ---- 6. Talents and recipe viewer ----
add_mr hqQqvaa4                 # Pufferfish's Skills (project ID)
add_mr emi                      # swap for "jei" if you prefer JEI

# ---- 7. Pin the versions we know we want (packwiz update skips pinned mods) ----
packwiz pin luckperms 2>/dev/null || echo "(pin luckperms by hand: check mods/ for its file name)"

packwiz refresh

# ---- 8. Report ----
echo
echo "== Side check (sodium, iris, iris-flw-compat should be client; luckperms server) =="
grep -H '^side' mods/*.pw.toml 2>/dev/null
if [ ${#failed[@]} -gt 0 ]; then
  echo
  echo "!! These did not add; check the slug or whether a NeoForge 1.21.1 build exists:"
  printf '   %s\n' "${failed[@]}"
fi
