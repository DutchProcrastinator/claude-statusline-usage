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

# reset time as local HH:MM (with weekday if more than 24h away); accepts epoch seconds or ISO 8601
fmt_reset() {
  local r=$1 ts
  case "$r" in
    '') return ;;
    *[!0-9.]*) ts=$(date -d "$r" +%s 2>/dev/null) ;;
    *) ts=${r%.*} ;;
  esac
  [ -z "$ts" ] && return
  if [ $((ts - $(date +%s))) -gt 86400 ]; then date -d "@$ts" '+%a %H:%M'; else date -d "@$ts" '+%H:%M'; fi
}

# one window: label, used_percentage, resets_at. Colored by share left: red < 10%, yellow < 30%
fmt() {
  local out rt
  out=$(awk -v l="$1" -v u="$2" 'BEGIN{r=100-u; c=(r<10)?"\033[31m":(r<30)?"\033[33m":""; e=(c=="")?"":"\033[0m"; printf "%s%s left: %.0f%%%s", c, l, r, e}')
  rt=$(fmt_reset "$3")
  [ -n "$rt" ] && out="$out (resets $rt)"
  printf '%s' "$out"
}

# Plan usage (subscription rate-limit windows), shown once the API has reported them
five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty' 2>/dev/null)
five_r=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty' 2>/dev/null)
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty' 2>/dev/null)
week_r=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty' 2>/dev/null)
usage=""
[ -n "$five" ] && usage=" | $(fmt 5h "$five" "$five_r")"
[ -n "$week" ] && usage="$usage | $(fmt 7d "$week" "$week_r")"
[ -z "$usage" ] && usage=" | Usage: --"

echo "$ctx$usage"
