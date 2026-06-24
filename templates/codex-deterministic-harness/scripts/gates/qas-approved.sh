#!/usr/bin/env bash
# Gate: independent verification exists AND is currently valid.
# The verifier (a fresh-context agent run) writes a report it alone produces;
# the implementer cannot forge it. We then RE-RUN the tests so a stale
# "APPROVED" cannot survive a later regression.
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

ticket="$(state_get ticket)"
is_configured "$ticket" || fail "no ticket set"

report="$ROOT/.workflow/reports/${ticket}-qas.md"
[ -f "$report" ] || fail "QAS report missing: .workflow/reports/${ticket}-qas.md (run: make verify)"

grep -qiE '^[[:space:]]*Verdict:[[:space:]]*APPROVED' "$report" \
  || fail "QAS report verdict is not APPROVED: $report"

# Forge resistance: re-derive, don't believe the stamp.
bash "$ROOT/scripts/gates/tests-pass.sh"

pass "independent verification APPROVED + tests green"
