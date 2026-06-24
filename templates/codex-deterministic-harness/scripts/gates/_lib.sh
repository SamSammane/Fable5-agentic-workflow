#!/usr/bin/env bash
# =============================================================================
# _lib.sh -- shared helpers for deterministic gate scripts
# =============================================================================
# Every gate sources this. A gate is a COMPUTATION, not a claim:
#   exit 0 = predicate holds (pass)   exit !=0 = predicate fails (block)
# Gates never trust what an agent says; they re-derive the fact.
# =============================================================================
set -euo pipefail

# Repo root, robust regardless of cwd (hooks, CI, manual runs).
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
export ROOT

STATE_FILE="$ROOT/.workflow/state.json"
CONFIG_FILE="$ROOT/.workflow/config.sh"

# Project-specific commands live in one substitutable file.
# shellcheck source=/dev/null
[ -f "$CONFIG_FILE" ] && source "$CONFIG_FILE"

pass() { echo "✅ $*"; }
fail() { echo "❌ $*" >&2; exit 1; }
warn() { echo "⚠️  $*" >&2; }
info() { echo "▶  $*"; }

# A value is "configured" if it is non-empty and not a leftover {{PLACEHOLDER}}.
is_configured() {
  case "${1:-}" in
    "" | *"{{"*) return 1 ;;
    *) return 0 ;;
  esac
}

require_jq() { command -v jq >/dev/null 2>&1 || fail "jq is required (https://stedolan.github.io/jq/)"; }

state_get() {
  require_jq
  [ -f "$STATE_FILE" ] || fail "missing $STATE_FILE (run: scripts/workflow.sh ticket <ID>)"
  jq -r ".$1 // empty" "$STATE_FILE"
}

# Allowed finite-state-machine transitions. The state lives in a FILE, not the
# conversation, so it cannot be faked by an agent emitting a string.
next_state() {
  case "$1" in
    NEEDS_AC)    echo READY ;;
    READY)       echo IMPLEMENTED ;;
    IMPLEMENTED) echo VERIFIED ;;
    VERIFIED)    echo PR_OPEN ;;
    PR_OPEN)     echo MERGED ;;
    *)           echo "" ;;
  esac
}

# The entry predicate (gate script name) required to ENTER a state.
gate_for() {
  case "$1" in
    READY)       echo ac-exists ;;
    IMPLEMENTED) echo tests-pass ;;
    VERIFIED)    echo qas-approved ;;
    PR_OPEN)     echo qas-approved ;;
    *)           echo "" ;;
  esac
}

is_valid_state() {
  case "$1" in
    NEEDS_AC | READY | IMPLEMENTED | VERIFIED | PR_OPEN | MERGED) return 0 ;;
    *) return 1 ;;
  esac
}
