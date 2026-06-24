# =============================================================================
# Orchestration as code. The control loop is THIS file; the model is a worker
# it calls. The sequence (implement -> verify -> pr) is guaranteed by make,
# not by the agent's compliance with prose.
#
# CODEX defaults to `codex exec` (non-interactive). Override for any provider:
#   make verify CODEX="claude -p"
# =============================================================================
SHELL := /usr/bin/env bash
CODEX ?= codex exec
T     ?= $(shell jq -r .ticket .workflow/state.json 2>/dev/null)

.PHONY: help install start state gates implement verify pr advance

help: ## show targets
	@grep -hE '^[a-z][a-zA-Z_-]*:.*##' $(MAKEFILE_LIST) | sed -E 's/:.*## / -> /' | sort

install: ## wire git hooks + chmod (run once after dropping the harness)
	@bash scripts/install-hooks.sh

state: ## print current ticket + FSM state
	@bash scripts/workflow.sh state

start: ## begin a ticket:  make start T=PREFIX-123
	@bash scripts/workflow.sh ticket $(T)

gates: ## run every gate locally (same set CI enforces)
	@for g in verify-state ac-exists commit-format secrets-scan forbidden-patterns tests-pass qas-approved; do \
		echo "── $$g ──"; bash scripts/gates/$$g.sh || exit 1; \
	done

implement: ## gate AC, then have the agent implement (no PR, no push)
	@bash scripts/gates/ac-exists.sh
	@$(CODEX) "Read AGENTS.md and specs/$(T)-*-spec.md. Implement $(T) to satisfy every acceptance criterion. Commit in SAFe format. Do NOT open a PR or push."
	@bash scripts/workflow.sh set IMPLEMENTED

verify: ## INDEPENDENT fresh-context verification, then gate it
	@$(CODEX) "You are an INDEPENDENT reviewer for $(T). Do NOT modify product code. Read the diff, check every acceptance criterion in specs/$(T)-*-spec.md, run the test suite, and write a report to .workflow/reports/$(T)-qas.md whose final line is exactly 'Verdict: APPROVED' or 'Verdict: BLOCKED'."
	@bash scripts/gates/qas-approved.sh
	@bash scripts/workflow.sh set VERIFIED

pr: ## only reachable when verified + green; then open the PR yourself
	@bash scripts/gates/qas-approved.sh
	@bash scripts/workflow.sh set PR_OPEN
	@echo "✅ all gates green -- safe to: git push / open PR"

advance: ## gated single-step transition to the next FSM state
	@bash scripts/workflow.sh advance
