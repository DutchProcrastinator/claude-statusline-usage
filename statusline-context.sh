#!/bin/bash
# Copyright (C) 2026 DutchProcrastinator
# SPDX-License-Identifier: GPL-3.0-or-later
input=$(cat)
transcript=$(echo "$input" | jq -r '.transcript_path')
tokens=$(jq -c 'select(.message.usage? != null)' "$transcript" 2>/dev/null \
  | tail -n 1 \
  | jq -r '.message.usage | (.input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens)' 2>/dev/null)
if [ -z "$tokens" ] || [ "$tokens" = "null" ]; then
  ctx="Context: 0K"
else
  ctx="Context: $((tokens / 1000))K"
fi

# Plan usage (subscription rate-limit windows), shown once the API has reported them
five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty' 2>/dev/null)
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty' 2>/dev/null)
# color by remaining share: red < 10%, yellow < 30%
fmt() { # label used_percentage
  awk -v l="$1" -v u="$2" 'BEGIN{r=100-u; c=(r<10)?"\033[31m":(r<30)?"\033[33m":""; e=(c=="")?"":"\033[0m"; printf "%s%s left: %.0f%%%s", c, l, r, e}'
}
# next reset: earliest reset time among the windows (epoch seconds or ISO 8601)
next_reset=""
for r in $(echo "$input" | jq -r '[.rate_limits.five_hour.resets_at, .rate_limits.seven_day.resets_at] | map(select(. != null)) | .[]' 2>/dev/null); do
  case "$r" in
    ''|*[!0-9.]*) ts=$(date -d "$r" +%s 2>/dev/null) ;;
    *) ts=${r%.*} ;;
  esac
  [ -n "$ts" ] && { [ -z "$next_reset" ] || [ "$ts" -lt "$next_reset" ]; } && next_reset=$ts
done

usage=""
[ -n "$five" ] && usage=" | $(fmt 5h "$five")"
[ -n "$week" ] && usage="$usage | $(fmt 7d "$week")"
[ -z "$usage" ] && usage=" | Usage: --"
if [ -n "$next_reset" ]; then
  if [ $((next_reset - $(date +%s))) -gt 86400 ]; then rt=$(date -d "@$next_reset" '+%a %H:%M'); else rt=$(date -d "@$next_reset" '+%H:%M'); fi
  usage="$usage | next reset: $rt"
fi

echo "$ctx$usage"
