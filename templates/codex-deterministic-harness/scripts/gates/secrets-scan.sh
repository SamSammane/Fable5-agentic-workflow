#!/usr/bin/env bash
# Gate: no obvious secrets in changed files.
# Best-effort regex screen -- NOT a replacement for a dedicated scanner,
# but a cheap deterministic block on the most common leaks. Scans the current
# content of each changed file (robust across git states, incl. unborn HEAD).
source "$(dirname "${BASH_SOURCE[0]}")/_lib.sh"

base="${MAIN_BRANCH:-main}"
if git -C "$ROOT" rev-parse --verify -q "origin/$base" >/dev/null; then
  files="$(git -C "$ROOT" diff --name-only "origin/$base...HEAD" 2>/dev/null || true)"
elif git -C "$ROOT" rev-parse --verify -q "$base" >/dev/null; then
  files="$(git -C "$ROOT" diff --name-only "$base...HEAD" 2>/dev/null || true)"
else
  files="$(git -C "$ROOT" diff --name-only --cached 2>/dev/null || true)"
fi
[ -n "$files" ] || { pass "no changed files to scan"; exit 0; }

# The harness's own gate scripts define detector regexes -- never scan them.
should_skip() {
  case "$1" in
    scripts/gates/* | .workflow/*) return 0 ;;
  esac
  if [ -f "$ROOT/.workflow/secrets-allow.txt" ]; then
    grep -qxF "$1" "$ROOT/.workflow/secrets-allow.txt" && return 0
  fi
  return 1
}

patterns='(-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|aws_secret_access_key|ghp_[A-Za-z0-9]{36}|xox[baprs]-[0-9A-Za-z-]+|sk-[A-Za-z0-9]{20,}|(api[_-]?key|secret|password|token)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"']{12,})'

hits=0
while IFS= read -r f; do
  [ -n "$f" ] || continue
  [ -f "$ROOT/$f" ] || continue # skip deletions
  should_skip "$f" && continue
  if grep -iEn "$patterns" "$ROOT/$f" >/dev/null 2>&1; then
    grep -iEn "$patterns" "$ROOT/$f" | sed "s|^|$f: |" >&2 || true
    hits=$((hits + 1))
  fi
done <<<"$files"

[ "$hits" -eq 0 ] || fail "potential secret(s) in $hits file(s)"
pass "no obvious secrets detected"
