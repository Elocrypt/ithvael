# Ithvael

NeoForge 1.21.1 pack managed with [packwiz](https://packwiz.infra.link/). Every mod is a small `.pw.toml` file that pins its exact version and hash, so the repo is the whole pack.

## First-time setup

1. Install packwiz and put it on your PATH.
2. From this folder, run `.\setup.ps1` in PowerShell (or `bash setup.sh` in Git Bash).
3. Read the report at the end: the side check and any mods that failed to add.
4. Commit: `git add -A && git commit -m "Batch 1: core"`.

## Everyday commands

| Task | Command |
| --- | --- |
| Add a mod from Modrinth | `packwiz mr add <slug>` |
| Add a mod from CurseForge | `packwiz cf add <curseforge url>` |
| Check for updates | `packwiz update --all` (review, then commit) |
| Lock a mod's version | `packwiz pin <name>` |
| Mark a mod client- or server-only | set `side = "client"` / `"server"` in its `.pw.toml`, then `packwiz refresh` |
| Rebuild the index after manual edits | `packwiz refresh` |
| Test locally | `packwiz serve` |

## Getting it to the server and players

- **Server and players:** use packwiz-installer. It reads `pack.toml` from this repo (keep the repo public, or host the files elsewhere), downloads from Modrinth and CurseForge, and installs only the right side's mods.
- **Players on Prism Launcher:** add packwiz-installer as a pre-launch command so the pack updates itself on every launch.
- **CurseForge app or Modrinth app users:** `packwiz cf export` / `packwiz mr export` make an importable file.

Some CurseForge mods block third-party downloads. packwiz and packwiz-installer will name them; download those by hand.

## Batch rules

- Add one batch at a time, boot the server, read the log, profile with spark, play a session.
- Update in tested groups only. Back up the world first.
