# TOOLS.md - Local Notes

Skills define _how_ tools work. This file is for _your_ specifics - the stuff that's unique to your setup.

## What Goes Here

Things like:

- Camera names and locations
- SSH hosts and aliases
- Preferred voices for TTS
- Speaker/room names
- Device nicknames
- Anything environment-specific

## Example

```markdown
### Cameras

- living-room -> Main area, 180 degree wide angle

### SSH

- home-server -> 192.168.1.100, user: admin

### TTS

- Preferred voice: "Nova"
```

## Notes

- Keep machine-local commands here, for example:
  - `powershell -ExecutionPolicy Bypass -File .\scripts\notion_schedule.ps1`
- Keep secrets in env vars or local config files, not in this document.
