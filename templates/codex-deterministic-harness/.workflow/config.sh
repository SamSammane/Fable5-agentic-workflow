#!/usr/bin/env bash
# =============================================================================
# config.sh -- the ONLY file you customize after dropping the harness.
# Replace every {{PLACEHOLDER}} with your project's real value/command.
# All gate scripts and hooks read from here, so substitution happens once.
# =============================================================================

# Identity / workflow
TICKET_PREFIX="{{TICKET_PREFIX}}"          # e.g. SAW, REN, PROJ
MAIN_BRANCH="{{MAIN_BRANCH}}"              # e.g. main

# Verification commands. A gate that cannot verify must FAIL, so leave these
# unset only if you intend that gate to block until configured.
TEST_COMMAND="{{TEST_COMMAND}}"            # e.g. "npm test" | "pytest -q" | "go test ./..."
LINT_COMMAND="{{LINT_COMMAND}}"            # e.g. "npm run lint"      ("" to skip)
TYPECHECK_COMMAND="{{TYPECHECK_COMMAND}}"  # e.g. "npm run type-check" ("" to skip)

export TICKET_PREFIX MAIN_BRANCH TEST_COMMAND LINT_COMMAND TYPECHECK_COMMAND
