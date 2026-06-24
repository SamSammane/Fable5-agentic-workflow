# Deterministic Harness — Design Rationale

## The core problem

You cannot make a stochastic model deterministic. So you make the **environment
around it** deterministic. Determinism belongs in the gates and the control
flow — never in the reasoning.

A harness earns its keep only when non-compliance becomes *impossible*, not
*discouraged*. A reminder (`echo "remember to run tests"`) is 0% binding. A
`pre-push` hook that re-runs the tests and exits non-zero is 100% binding.

## Claims vs. computations

Every weak gate is a **claim** the model emits: "Ready for QAS", "AC confirmed".
Every strong gate is a **computation** the harness performs and the model cannot
forge:

- "tests pass" → the harness runs the tests and reads `$?`.
- "AC exists" → the harness greps the spec.
- "independently verified" → a report file produced by a *separate* run, plus a
  test re-run so a stale verdict can't survive.

Forge resistance is the whole game: **the evidence for a gate must only be
producible by the actor authorized to produce it**, and wherever possible the
gate *re-derives* the fact rather than trusting a stamp.

## The determinism ladder

From weakest to strongest. A useful harness pushes as much as possible toward
the bottom.

| Rung | Mechanism                          | Binding? | Here |
| ---- | ---------------------------------- | -------- | ---- |
| 1 | Prose reminder                        | no       | AGENTS.md hints only |
| 2 | Tool restriction / sandbox            | yes      | `.codex/config.toml` |
| 3 | Pre-action deny (Claude PreToolUse)   | yes*     | optional add-on |
| 4 | Refuse-to-stop (Claude Stop hook)     | yes*     | optional add-on |
| 5 | State file + hook guard               | yes      | `.workflow/` + `.githooks/` |
| 6 | CI / server-side required check       | yes      | `codex-gates.yml` |

\* Rungs 3–4 are Claude-Code-only. We deliberately put the load-bearing gates on
rungs 5–6 so they survive under Codex, which has no in-session interception.

## Determinism stops at judgment

Two kinds of gate, and only one can be deterministic:

- **Mechanical** (AC present, tests green, commit format, no secrets, no
  forbidden pattern) → hard, deterministic, zero model discretion.
- **Judgment** ("is this design sound? secure? the right pattern?") → cannot be
  reduced to a grep. So we don't fake determinism. We keep a probabilistic
  verifier (a fresh-context agent run) but make its **invocation** deterministic:
  `qas-approved.sh` won't pass without the report, and `make verify` is the only
  blessed way to produce it. The *verdict* stays probabilistic; the *fact that
  independent review ran* is enforced.

Pretending judgment is deterministic is how you get theater dressed as rigor.
This harness refuses that.

## Orchestration is code, the model is the worker

The biggest lever: don't ask the model to *be* the orchestrator by following a
flowchart. Encode the sequence in `make` (or any script). `make pr` is
physically unreachable until `make verify` succeeded, which is unreachable until
`ac-exists` passed. The control flow is guaranteed by the driver, not by the
model's good intentions.

## What this is NOT

- Not a replacement for real secret scanning or SAST — `secrets-scan.sh` is a
  cheap screen.
- Not an org chart. Eleven role personas wearing one model add handoff cost, not
  capability. Three responsibilities (implement / verify / ship) is enough.
- Not opinionated about your stack. One file (`.workflow/config.sh`) carries all
  project specifics.
