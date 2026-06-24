# Install

The template's contents map directly onto your repo root.

## 1. Drop the files

```bash
# from your target repo root
cp -r /path/to/codex-deterministic-harness/. .
```

This places `AGENTS.md`, `Makefile`, `.codex/`, `.workflow/`, `scripts/`,
`.githooks/`, and `.github/workflows/codex-gates.yml` at the root. If you
already have an `AGENTS.md` or `Makefile`, merge rather than overwrite.

## 2. Fill in the one config file

Edit `.workflow/config.sh` — replace every `{{PLACEHOLDER}}`:

```bash
TICKET_PREFIX="SAW"
MAIN_BRANCH="main"
TEST_COMMAND="npm test"          # whatever proves your code works
LINT_COMMAND="npm run lint"      # "" to skip
TYPECHECK_COMMAND="npm run type-check"   # "" to skip
```

Also set `model` in `.codex/config.toml`.

## 3. Wire the hooks

```bash
make install          # sets core.hooksPath=.githooks and chmod +x
```

> Hooks live in `.githooks/` and are activated via `core.hooksPath`, so they're
> version-controlled and shared — no per-clone `.git/hooks` copying.

## 4. Verify the plumbing

```bash
make start T=SAW-123        # creates state.json entry
make state                  # ticket: SAW-123 / state: NEEDS_AC
bash scripts/gates/ac-exists.sh    # should fail until you write the spec's AC
```

## 5. Use it

```bash
make implement     # gated on AC; agent implements
make verify        # independent run writes + gates the QAS report
make pr            # only succeeds when verified + green
```

## Requirements

- `bash`, `git`, `jq`
- Codex CLI (or any agent CLI — override `CODEX="..."` in make targets)
- GitHub Actions for the CI backstop; mark **Codex Gates** a required check in
  branch protection so it cannot be bypassed.

## Notes for dropping into the Codex open-source repo

- Everything is provider-neutral except `.codex/config.toml` and the Codex
  phrasing in `AGENTS.md`; the gates/hooks/CI are pure bash.
- The CI job intentionally fails on an unconfigured template (placeholder
  commands, no spec). That's correct — it proves the gates are live. Configure
  step 2 before expecting green.
