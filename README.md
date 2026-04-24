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

## Example Install

Install a single skill:

```powershell
python C:/Users/lee/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py --repo liliang183/codex-skills --path tutor
```

Install multiple skills:

```powershell
python C:/Users/lee/.codex/skills/.system/skill-installer/scripts/install-skill-from-github.py --repo liliang183/codex-skills --path tutor tutor-setup obsidian-cli
```
