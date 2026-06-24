#!/usr/bin/env bash
# Gate: tests actually pass. The agent does NOT get to report this --
# the gate re-runs the suite and reads the real exit code.
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

is_configured "${TEST_COMMAND:-}" \
  || fail "TEST_COMMAND not configured in .workflow/config.sh"

info "$TEST_COMMAND"
if ! eval "$TEST_COMMAND"; then
  fail "test suite failed -- any 'tests pass' claim is stale"
fi

if is_configured "${TYPECHECK_COMMAND:-}"; then
  info "$TYPECHECK_COMMAND"
  eval "$TYPECHECK_COMMAND" || fail "type check failed"
fi

if is_configured "${LINT_COMMAND:-}"; then
  info "$LINT_COMMAND"
  eval "$LINT_COMMAND" || fail "lint failed"
fi

pass "tests / typecheck / lint green"
