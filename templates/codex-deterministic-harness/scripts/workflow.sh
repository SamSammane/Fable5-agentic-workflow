#!/usr/bin/env bash
# =============================================================================
# workflow.sh -- the finite state machine, as code.
# State lives in .workflow/state.json (single source of truth), NOT in chat.
#
#   workflow.sh state            print current ticket + state
#   workflow.sh ticket <ID>      start a ticket; reset state to NEEDS_AC
#   workflow.sh advance          GATED transition to the next legal state
#   workflow.sh set <STATE>      raw set (escape hatch / repair; ungated)
#   workflow.sh gate <name>      run a single gate script by name
# =============================================================================
source "$(dirname "${BASH_SOURCE[0]}")/gates/_lib.sh"
require_jq

now() { date -u +%Y-%m-%dT%H:%M:%SZ; }

write_state() { # $1=key $2=value
  local tmp
  tmp="$(mktemp)"
  jq --arg k "$1" --arg v "$2" --arg t "$(now)" \
    '.[$k]=$v | .updated=$t' "$STATE_FILE" >"$tmp" && mv "$tmp" "$STATE_FILE"
}

cmd="${1:-state}"
case "$cmd" in
  state)
    echo "ticket: $(state_get ticket)"
    echo "state:  $(state_get state)"
    ;;
  ticket)
    [ -n "${2:-}" ] || fail "usage: workflow.sh ticket <ID>"
    write_state ticket "$2"
    write_state state NEEDS_AC
    pass "ticket=$2 state=NEEDS_AC"
    ;;
  set)
    [ -n "${2:-}" ] || fail "usage: workflow.sh set <STATE>"
    is_valid_state "$2" || fail "illegal state: $2"
    write_state state "$2"
    pass "state=$2 (ungated set)"
    ;;
  advance)
    cur="$(state_get state)"
    nxt="$(next_state "$cur")"
    [ -n "$nxt" ] || fail "no transition from terminal/unknown state '$cur'"
    g="$(gate_for "$nxt")"
    if [ -n "$g" ]; then
      info "gate for $nxt: $g"
      bash "$ROOT/scripts/gates/$g.sh"
    fi
    write_state state "$nxt"
    pass "advanced: $cur -> $nxt"
    ;;
  gate)
    [ -n "${2:-}" ] || fail "usage: workflow.sh gate <name>"
    bash "$ROOT/scripts/gates/$2.sh"
    ;;
  *)
    fail "unknown command: $cmd"
    ;;
esac
