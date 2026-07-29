# AI Skill Backup Repository

This repository keeps the real shared skill folders in `.agents/skills` and the lock file in `skills-lock.json`.

`.claude/skills` is intentionally excluded from Git because it contains Windows Junctions that should be recreated on each machine instead of committed as tracked content.

## Included in Git

- `.agents/skills/`
- `skills-lock.json`
- `setup-windows.ps1`
- `README.md`

## Excluded from Git

- `.claude/skills/`
- `.env`, `.env.*`
- `settings.local.json`, `*.local.json`
- `node_modules/`
- common certificate, key, token, and credentials files

## Restore On Another Windows PC

1. Clone this repository.
2. Open PowerShell in the repository root.
3. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-windows.ps1
```

The script reads every real skill folder in `.agents/skills` and creates a matching Junction under `.claude/skills`.

## What The Script Checks

- `.agents/skills` must exist
- `.claude` and `.claude/skills` are created if missing
- existing correct Junctions are kept as-is
- existing wrong Junctions or normal folders with the same name stop the script with an error
- final skill counts must match between `.agents/skills` and `.claude/skills`
