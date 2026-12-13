# HANDOFF.md

## Completed
- Built the status line: `Context: NK | 5h left: X% (resets T) | 7d left: Y% (resets T)`.
- Added color thresholds (yellow <30% left, red <10%), per-window reset times, and `test.sh` (8 checks).
- Files: `statusline-context.sh`, `test.sh`, `README.md`, `AGENTS.md`, `TASKS.md`, `DECISIONS.md`.
- Public GPL-3.0-or-later repo: https://github.com/DutchProcrastinator/claude-statusline-usage
- Verified working in the live Claude Code session.

## Current State
- Clean working tree on `main`, pushed to `origin`. All tests pass.
- Live copy `~/.claude/statusline-context.sh` matches the repo version.

## Next Step
No tasks queued. If changing the script, edit `statusline-context.sh`, add a case to `test.sh`,
run `./test.sh`, then copy it to `~/.claude/statusline-context.sh`.
