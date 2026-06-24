#!/usr/bin/env bash
# Gate: .workflow/state.json holds a legal state value (tamper check).
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

st="$(state_get state)"
is_valid_state "$st" || fail "illegal workflow state: '$st'"
pass "workflow state '$st' is valid"
