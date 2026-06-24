#!/usr/bin/env bash
# Gate: commit subject follows  type(scope): description [PREFIX-123]
# Usable two ways:
#   commit-format.sh <path-to-COMMIT_EDITMSG>   (from commit-msg hook)
#   commit-format.sh                            (validates HEAD, for CI)
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

msg_file="${1:-}"
if [ -n "$msg_file" ] && [ -f "$msg_file" ]; then
  subject="$(head -1 "$msg_file")"
else
  subject="$(git -C "$ROOT" log -1 --pretty=%s)"
fi

# Merge / revert commits are exempt.
case "$subject" in
  Merge\ * | Revert\ *) pass "exempt commit: $subject"; exit 0 ;;
esac

prefix="${TICKET_PREFIX:-}"
is_configured "$prefix" || fail "TICKET_PREFIX not configured in .workflow/config.sh"

regex="^(feat|fix|docs|chore|refactor|test|perf|build|ci|style|revert)(\([^)]+\))?: .+ \[${prefix}-[0-9]+\]$"
echo "$subject" | grep -qE "$regex" \
  || fail "bad commit subject:
    '$subject'
  expected: type(scope): description [${prefix}-123]"

pass "commit subject OK"
