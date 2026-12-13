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
usage=""
[ -n "$five" ] && usage=" | 5h left: $(awk -v u="$five" 'BEGIN{printf "%.0f", 100-u}')%"
[ -n "$week" ] && usage="$usage | 7d left: $(awk -v u="$week" 'BEGIN{printf "%.0f", 100-u}')%"
[ -z "$usage" ] && usage=" | Usage: --"

echo "$ctx$usage"
