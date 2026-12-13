# AGENTS.md

Claude Code status line script: context size + remaining plan usage. Stack: bash + jq. Single file: `statusline-context.sh`.

## Cold start
- Read `HANDOFF.md` (if present), `TASKS.md`, `DECISIONS.md` before exploring or editing.

## State sync
- Verify the test command below before and after changes.
- Keep `TASKS.md`, `DECISIONS.md`, `README.md`, `HANDOFF.md` current.
- Keep this file strictly under 60 lines.

## Coding standards
- Plain bash + jq only; no other dependencies.
- Never fail or print errors to the status line: tolerate missing fields (`// empty`, `2>/dev/null`).
- Output must be a single line.
- Keep the SPDX GPL-3.0-or-later header.
- `resets_at` may be epoch seconds or ISO 8601; handle both.
- Live copy is `~/.claude/statusline-context.sh`; copy this file there after changes.

## Verification
Run `./test.sh` (all checks must print `ok`). Manual example:
```
echo '{"transcript_path":"/nonexistent","rate_limits":{"five_hour":{"used_percentage":23.5},"seven_day":{"used_percentage":7}}}' | bash statusline-context.sh
```
Expected: `Context: 0K | 5h left: 76% | 7d left: 93%`. Without `rate_limits`: `Context: 0K | Usage: --`.

## Git
- Small atomic commits after verified changes; `git push` to `origin` without asking.
