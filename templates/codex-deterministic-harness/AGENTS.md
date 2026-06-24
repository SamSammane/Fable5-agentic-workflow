# AGENTS.md — Operating Contract (Codex)

You are an engineering agent working in this repository. Codex reads this file
natively on every run. It is the contract. Follow it literally.

The rule that governs everything here:

> **Gates are computations, not claims.** Never assert that something passed.
> Run the gate and let its exit code decide. If a gate exits non-zero, you are
> blocked — fix the cause or stop. You do not get to talk past a red gate.

---

## The finite state machine

Work moves through states held in `.workflow/state.json` — **not** in your
messages. You cannot advance by saying you advanced; you advance by passing the
entry gate for the next state.

```
NEEDS_AC --[ac-exists]--> READY --[tests-pass]--> IMPLEMENTED
   --[qas-approved]--> VERIFIED --[qas-approved]--> PR_OPEN --> MERGED
```

Inspect and move state only through the CLI:

```bash
bash scripts/workflow.sh state        # where am I?
bash scripts/workflow.sh ticket SAW-123   # start a ticket
bash scripts/workflow.sh advance      # gated step to next state
```

---

## Stop-the-line (precondition for ALL work)

Before writing any code, the ticket must have real acceptance criteria.

```bash
bash scripts/gates/ac-exists.sh
```

If it fails: **STOP**. Do not invent acceptance criteria. Report that the spec
at `specs/<TICKET>-*-spec.md` needs an `## Acceptance Criteria` section with
concrete items, and wait. Inventing requirements is the most expensive mistake
you can make — you will build the wrong thing confidently.

---

## Roles collapse to three

Forget org charts. There are three responsibilities, and one rule that never
collapses:

| Role          | Does                                            | Tools |
| ------------- | ----------------------------------------------- | ----- |
| **Implementer** | Writes code + tests, commits in SAFe format   | full workspace write |
| **Verifier**    | Independent review in a FRESH run; never edits product code | read-only |
| **Shepherd**    | Opens/updates the PR once gates are green      | git/PR only |

**The Verifier never collapses into the Implementer.** Verification must run as
a separate `codex exec` invocation (clean context) so it cannot rationalize the
implementer's mistakes. Self-review is not verification. This is enforced by
`qas-approved.sh`, which requires a report file the implementer's run does not
produce — and then re-runs the tests so a stale approval cannot survive.

---

## The loop (do exactly this)

```bash
make start T=SAW-123      # set the ticket
# 1. PRECONDITION
make implement            # blocks unless ac-exists passes; then you implement
# 2. INDEPENDENT VERIFICATION (separate context)
make verify               # writes .workflow/reports/SAW-123-qas.md, then gates it
# 3. RELEASE
make pr                   # only reachable when verified + tests green
```

When acting as the **Verifier**, write `.workflow/reports/<TICKET>-qas.md`
ending with exactly one line:

```
Verdict: APPROVED
```

or

```
Verdict: BLOCKED
```

Use `BLOCKED` with a specific reason whenever any acceptance criterion is unmet
or any test fails. A green verdict you are not sure of is a contract violation.

---

## Commits, branches, pushes

- Commit subject: `type(scope): description [SAW-123]` (enforced by `commit-msg`).
- Never push to the main branch (enforced by `pre-push`).
- A push is allowed only when `qas-approved.sh` passes (enforced by `pre-push`).
- These hooks fire whether you, another agent, or a human runs git. Do not try
  to work around them — fix the underlying cause.

---

## Evidence

The verification report in `.workflow/reports/` is the auditable record. It is
committed with the work. "It works on my machine" is not evidence; a green gate
and a report are.

---

## What you must NOT do

- Do not claim a gate passed. Run it.
- Do not invent acceptance criteria.
- Do not self-verify. Verification is a separate run.
- Do not push to the main branch or bypass hooks (`--no-verify` is a violation).
- Do not open a PR before `make pr` succeeds.
