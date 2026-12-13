#!/bin/bash
# Copyright (C) 2026 DutchProcrastinator
# SPDX-License-Identifier: GPL-3.0-or-later
cd "$(dirname "$0")" || exit 1
fail=0
check() {
  local name=$1 input=$2 want=$3 got
  got=$(echo "$input" | bash statusline-context.sh)
  if [ "$got" = "$want" ]; then echo "ok   $name"; else echo "FAIL $name: got '$got', want '$want'"; fail=1; fi
}

check "both windows" '{"transcript_path":"/x","rate_limits":{"five_hour":{"used_percentage":23.5},"seven_day":{"used_percentage":7}}}' "Context: 0K | 5h left: 76% | 7d left: 93%"
check "five hour only" '{"transcript_path":"/x","rate_limits":{"five_hour":{"used_percentage":50}}}' "Context: 0K | 5h left: 50%"
check "no rate limits" '{"transcript_path":"/x"}' "Context: 0K | Usage: --"
check "exhausted (red)" '{"transcript_path":"/x","rate_limits":{"five_hour":{"used_percentage":100},"seven_day":{"used_percentage":100}}}' $'Context: 0K | \033[31m5h left: 0%\033[0m | \033[31m7d left: 0%\033[0m'
check "low (yellow)" '{"transcript_path":"/x","rate_limits":{"five_hour":{"used_percentage":80}}}' $'Context: 0K | \033[33m5h left: 20%\033[0m'

# context from a transcript
t=$(mktemp); trap 'rm -f "$t"' EXIT
echo '{"message":{"usage":{"input_tokens":1000,"cache_creation_input_tokens":2000,"cache_read_input_tokens":84000}}}' > "$t"
check "context from transcript" "{\"transcript_path\":\"$t\"}" "Context: 87K | Usage: --"

exit $fail
