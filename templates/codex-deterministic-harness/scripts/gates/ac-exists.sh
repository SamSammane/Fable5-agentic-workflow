#!/usr/bin/env bash
# Gate: READY -- a spec with real acceptance criteria must exist for the ticket.
# Replaces the prose "Stop-the-Line" reminder with a check the agent cannot skip.
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

ticket="$(state_get ticket)"
is_configured "$ticket" || fail "no ticket set (run: scripts/workflow.sh ticket <ID>)"

spec="$(ls "$ROOT"/specs/"$ticket"-*-spec.md 2>/dev/null | head -1 || true)"
[ -n "$spec" ] || fail "no spec found at specs/${ticket}-*-spec.md"

grep -qiE '^#{1,6}[[:space:]]*Acceptance Criteria' "$spec" \
  || fail "spec has no '## Acceptance Criteria' heading: $spec"

# The section must actually contain list items, not just a heading.
if ! awk '
  /^#{1,6}[[:space:]]*[Aa]cceptance [Cc]riteria/ {grab=1; next}
  grab && /^#{1,6}[[:space:]]/ {grab=0}
  grab && /^[[:space:]]*([-*]|[0-9]+\.|\[[ xX]\])/ {found=1}
  END {exit !found}
' "$spec"; then
  fail "Acceptance Criteria section is empty in $spec"
fi

pass "acceptance criteria present in $spec"
