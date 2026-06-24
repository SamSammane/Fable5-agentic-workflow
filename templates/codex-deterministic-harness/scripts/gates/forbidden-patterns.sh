#!/usr/bin/env bash
# Gate: changed files must not match any regex in .workflow/forbidden.txt
# This is the generic, reusable form of project pattern rules
# (e.g. "no direct prisma calls -- use withUserContext"). One regex per line;
# lines starting with # are comments. Empty file = always passes.
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

rules="$ROOT/.workflow/forbidden.txt"
[ -f "$rules" ] || { pass "no forbidden.txt -- skipping"; exit 0; }

base="${MAIN_BRANCH:-main}"
if git -C "$ROOT" rev-parse --verify -q "origin/$base" >/dev/null; then
  files="$(git -C "$ROOT" diff --name-only "origin/$base...HEAD")"
else
  files="$(git -C "$ROOT" diff --name-only --cached)"
fi
[ -n "$files" ] || { pass "no changed files"; exit 0; }

violations=0
while IFS= read -r rule; do
  case "$rule" in "" | \#*) continue ;; esac
  while IFS= read -r f; do
    [ -f "$ROOT/$f" ] || continue
    if grep -nE "$rule" "$ROOT/$f" >/dev/null 2>&1; then
      grep -nE "$rule" "$ROOT/$f" | sed "s|^|$f: |" >&2
      violations=$((violations + 1))
    fi
  done <<<"$files"
done <"$rules"

[ "$violations" -eq 0 ] || fail "$violations forbidden-pattern violation(s)"
pass "no forbidden patterns"
