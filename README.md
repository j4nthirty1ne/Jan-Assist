# OpenClaw Workspace

This repository contains a portable OpenClaw workspace for a personal assistant setup.

It keeps the shared workspace rules, identity files, and helper scripts in Git while leaving private user data and machine-local runtime state out of the repo.

## What Is Here

- `AGENTS.md` - workspace operating rules and session workflow
- `SOUL.md` - assistant personality and behavioral guidance
- `IDENTITY.md` - local assistant identity
- `HEARTBEAT.md` - optional periodic-check instructions
- `scripts/notion_schedule.ps1` - PowerShell helper to query Notion schedule/task data
- `USER.example.md` - template for local user profile
- `MEMORY.example.md` - template for local long-term memory
- `TOOLS.example.md` - template for local machine-specific notes

## What Stays Local

These files are intentionally ignored and should not be committed:

- `.openclaw/`
- `USER.md`
- `MEMORY.md`
- `TOOLS.md`
- `memory/*.md`
- local `.env` files

## Getting Started

1. Clone the repo into your OpenClaw workspace directory.
2. Create local copies of the example files:
   - `USER.example.md` -> `USER.md`
   - `MEMORY.example.md` -> `MEMORY.md`
   - `TOOLS.example.md` -> `TOOLS.md`
3. Add any local secrets to `.env` or your user-level config, not to tracked files.
4. Update the local files with your own user context, memory, and environment notes.

## Notion Script

`scripts/notion_schedule.ps1` reads:

- `NOTION_API_KEY`
- optional `NOTION_CALENDAR_DATA_SOURCE_ID`
- optional `NOTION_TASKS_DATA_SOURCE_ID`

The script looks for `NOTION_API_KEY` in:

- the current environment
- `~/.config/notion/api_key`
- `workspace/.env`
- the parent OpenClaw `.env`

Example:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\notion_schedule.ps1
```

## Notes

- Keep repo files shareable.
- Keep personal context in ignored local files.
- Commit only templates, scripts, and reusable workspace instructions.
