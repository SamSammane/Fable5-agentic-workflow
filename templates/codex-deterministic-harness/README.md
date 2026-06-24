# Codex Deterministic Harness (template)

A small, **provider-agnostic** harness that turns workflow *intentions* into
*mechanisms*. Built Codex-first (reads `AGENTS.md`, configured via
`.codex/config.toml`), but every gate is plain bash + git hooks + CI, so it
enforces identically under Codex, Claude Code, or a human.

## Why it exists

Most agent "methodologies" are prose the model may ignore: "Ready for QAS",
"AC confirmed", "tests pass". A stochastic model emits those strings whether or
not they're true. This harness replaces **claims** with **computations**:

| Prose claim (ignorable)      | Gate (re-derived, enforced)                     |
| ---------------------------- | ----------------------------------------------- |
| "acceptance criteria exist"  | `ac-exists.sh` greps the spec for real AC items |
| "all tests pass"             | `tests-pass.sh` re-runs the suite, reads exit code |
| "commit is well-formatted"   | `commit-msg` hook regex                         |
| "independently reviewed"     | `qas-approved.sh` requires a fresh-run report + re-runs tests |
| "Ready for PR"               | `pre-push` hook blocks the push until gates pass |

State lives in `.workflow/state.json` (a file, a real FSM), not in the chat.

## The three things that make it deterministic

1. **State in a file**, transitioned only through `scripts/workflow.sh` with a
   passing entry gate — not by an agent emitting a string.
2. **Gates are git hooks + CI**, so they fire regardless of which model drives.
   Claude-Code-specific hooks would vanish under Codex; these don't.
3. **Forge resistance**: verification requires an artifact the implementer's run
   can't produce, and gates re-run the tests so a stale "APPROVED" dies.

## Layout

```
AGENTS.md                     # Codex operating contract (the methodology)
Makefile                      # orchestration-as-code: implement -> verify -> pr
.codex/config.toml            # Codex CLI: least-privilege approval + sandbox
.workflow/
  state.json                  # the FSM state (single source of truth)
  config.sh                   # the ONLY file you customize (commands, prefix)
  forbidden.txt               # project pattern rules (regex per line)
  reports/                    # committed verification evidence
scripts/
  workflow.sh                 # FSM CLI (state / ticket / advance / set / gate)
  install-hooks.sh            # core.hooksPath + chmod
  gates/                      # the computations; exit code = verdict
    ac-exists / tests-pass / commit-format / secrets-scan /
    forbidden-patterns / qas-approved / verify-state
.githooks/                    # commit-msg, pre-commit, pre-push
.github/workflows/codex-gates.yml   # CI backstop (required check)
```

See [INSTALL.md](INSTALL.md) to drop it in, and
[docs/DETERMINISTIC-HARNESS.md](docs/DETERMINISTIC-HARNESS.md) for the design
rationale and the determinism ladder.
