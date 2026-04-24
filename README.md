# codex-skills

Backup and distribution repo for local Codex skills.

## Included Skills

- `defuddle`
- `doc`
- `excalidraw-diagram`
- `figma`
- `figma-implement-design`
- `mermaid-visualizer`
- `obsidian-bases`
- `obsidian-canvas-creator`
- `obsidian-cli`
- `obsidian-markdown`
- `pdf`
- `playwright`
- `screenshot`
- `slides`
- `tutor`
- `tutor-setup`

## Notes

- This repo intentionally excludes `.system` and `codex-primary-runtime`.
- After installing or updating skills on another machine, restart Codex.

## Sync Workflow

Recommended workflow on another machine:

1. Clone this repo once.
2. Run `git pull` inside the repo when you want the latest skills.
3. Run the sync script to install missing skills or update existing ones.

## Windows

Install only missing skills:

```powershell
.\scripts\sync-skills.ps1
```

Update already installed skills too:

```powershell
.\scripts\sync-skills.ps1 -UpdateExisting
```

Sync only selected skills:

```powershell
.\scripts\sync-skills.ps1 -Skill tutor,obsidian-cli
```

Sync to a custom target directory:

```powershell
.\scripts\sync-skills.ps1 -TargetRoot D:\temp\codex-skills-test
```

## macOS

Install only missing skills:

```bash
./scripts/sync-skills.sh
```

Update already installed skills too:

```bash
./scripts/sync-skills.sh --update-existing
```

Sync only selected skills:

```bash
./scripts/sync-skills.sh --skill tutor,obsidian-cli
```

Sync to a custom target directory:

```bash
./scripts/sync-skills.sh --target-root /tmp/codex-skills-test
```

## Direct Install Alternative

If you only want to install one or two skills without cloning the repo, you can still use the installer directly.

Install a single skill:

```powershell
python C:/Users/lee/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py --repo liliang183/codex-skills --path tutor
```

Install multiple skills:

```powershell
python C:/Users/lee/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py --repo liliang183/codex-skills --path tutor tutor-setup obsidian-cli
```
