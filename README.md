# agents

Personal collection of agent skills and customizations (Antigravity / cross-agent `skills/<name>/SKILL.md` format).

## Layout

- `skills/jai/` — Jai programming language reference, idioms, gotchas, and `how_to/` index (kept synced with the installed compiler beta in `C:\Dev\jai`).
- `skills/jai-update/` — Runbook for installing a new Jai compiler beta from `Downloads`, archiving zips in `C:\Users\matij\Dropbox\jai-zips\`, tracking distro patches locally, and updating `skills/jai/`.

## Global Wiring (Antigravity)

Registered globally via `~/.gemini/config/skills.json`:

```json
{
  "entries": [
    {
      "path": "C:/Dev/agents/skills"
    }
  ]
}
```
