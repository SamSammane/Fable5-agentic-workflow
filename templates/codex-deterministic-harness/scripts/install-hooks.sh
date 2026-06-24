#!/usr/bin/env bash
# Wire git to the tracked hooks and make everything executable.
# Idempotent -- safe to run any time after dropping the harness.
set -euo pipefail
ROOT="$(git rev-parse --show-toplevel)"

git -C "$ROOT" config core.hooksPath .githooks
chmod +x "$ROOT"/.githooks/* 2>/dev/null || true
chmod +x "$ROOT"/scripts/*.sh "$ROOT"/scripts/gates/*.sh 2>/dev/null || true

echo "✅ core.hooksPath = .githooks"
echo "✅ hooks + gate scripts marked executable"
echo "Next: edit .workflow/config.sh, then 'make start T=${TICKET_PREFIX:-PREFIX}-123'"
