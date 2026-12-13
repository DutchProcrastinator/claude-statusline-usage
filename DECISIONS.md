# DECISIONS.md — Architecture Decision Log

Format: [YYYY-MM-DD] Decision — Reason

- [2026-12-13] Implement as a status line command script, not a mod — it is simple, portable and needs only bash + jq.
- [2026-12-13] Show usage as percent *left*, not used — user preference.
- [2026-12-13] Read usage from `rate_limits` in the status line JSON input — avoids any extra API calls.
- [2026-12-13] License GPL-3.0-or-later; public repository.
