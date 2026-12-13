# claude-statusline-usage

A Claude Code status line script (bash + jq) that always shows the current context size and how much of your plan usage is left:

```
Context: 87K | 5h left: 76% (resets 14:30) | 7d left: 93% (resets Thu 09:00)
```

- **Context** – input tokens of the last response (uncached + cache writes + cache reads), in K.
- **5h left / 7d left** – remaining share of the 5-hour and weekly rate-limit windows, read from `rate_limits` in the status line input.
- **resets** – local reset time of each window (with weekday if more than 24h away), from `resets_at`.
- Usage turns yellow under 30% left and red under 10% left.
- Shows `Usage: --` until the API has reported rate limits (or if your plan doesn't report them).

## Requirements

`bash` and `jq`.

## Install

```bash
mkdir -p ~/.claude
cp statusline-context.sh ~/.claude/statusline-context.sh
chmod +x ~/.claude/statusline-context.sh
```

Add to `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/statusline-context.sh"
}
```

## Test

```bash
./test.sh
```

Or by hand:

```bash
echo '{"transcript_path":"/nonexistent","rate_limits":{"five_hour":{"used_percentage":23.5},"seven_day":{"used_percentage":7}}}' | bash statusline-context.sh
# Context: 0K | 5h left: 76% | 7d left: 93%
```

## Project docs

`AGENTS.md`, `TASKS.md`, `DECISIONS.md`, `HANDOFF.md` track project state for AI-assisted work.

## License

GPL-3.0-or-later. See `LICENSE`.
