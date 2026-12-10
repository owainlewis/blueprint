# Workflow and RSI templates

Copy-paste starter files for [The modern agentic coding workflow](../guides/modern-agentic-workflow.md) and [Goal-driven recursive self-improvement loops](../guides/rsi-goal-loops.md).

## Core files

| File | Copy to | Purpose |
|---|---|---|
| [AGENTS.md](AGENTS.md) | Repo root `AGENTS.md` (with `@AGENTS.md` in `CLAUDE.md`), or global `~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md`, or `~/.gemini/config/GEMINI.md` | Short tool-agnostic engineering rules pointing to `WORKFLOW.md` |
| [WORKFLOW.md](WORKFLOW.md) | Repo root `WORKFLOW.md` (or shared global path referenced by your agent config) | Single self-contained delivery playbook with inline fresh-review checklist |
| [principles.md](principles.md) | Repo root `principles.md` | Product boundaries, hard invariants, anti-fluff gate, and stop rule |
| [PULL_REQUEST_TEMPLATE.md](PULL_REQUEST_TEMPLATE.md) | `.github/pull_request_template.md` | Blueprint's canonical PR template enforced by GitHub and agents |

## Check scripts

Pick the script closest to your stack, copy it to `./check.sh` in your repository root (or subpackage root), run `chmod +x check.sh`, and call `./check.sh` from `.github/workflows/ci.yml` after toolchain and dependency setup (see [Set up verification](../guides/verification.md#2-ci-runs-the-same-checks)).

- [check/check-go-web.sh](check/check-go-web.sh): Go backend with optional frontend (`WEB_DIR`, defaults to `web`) built before Go tests so embedded assets stay fresh.
- [check/check-ts.sh](check/check-ts.sh): TypeScript and Node repository with formatting, lint, typecheck, non-interactive tests, and build.
- [check/check-python.sh](check/check-python.sh): Python repository with `.venv/bin` detection, Ruff format and lint, Mypy, and `python3 -m pytest`.

## Prompts

- [prompts/generate-check.md](prompts/generate-check.md): Inspect a repository, generate `./check.sh` or `just check`, and wire CI to call it after dependency install.
- [prompts/fresh-review.md](prompts/fresh-review.md): Standalone read-only diff review prompt for fresh subagents or a separate CLI (`codex exec`, `claude -p`).
- [prompts/rsi-goal.md](prompts/rsi-goal.md): Bounded, autonomous recursive self-improvement session prompt.

## Two-minute setup

1. Copy [AGENTS.md](AGENTS.md) into your repository root (add `@AGENTS.md` to `CLAUDE.md` for Claude Code) or your global agent rules file.
2. Copy [WORKFLOW.md](WORKFLOW.md) next to it. It is self-contained and needs no extra prompt files to run.
3. Copy the matching script from [Check scripts](#check-scripts) to `./check.sh` and `chmod +x check.sh`, or run [prompts/generate-check.md](prompts/generate-check.md) to generate one tailored to your repo.
4. Copy [PULL_REQUEST_TEMPLATE.md](PULL_REQUEST_TEMPLATE.md) to `.github/pull_request_template.md`.
5. Copy [principles.md](principles.md) to your repository root before running any autonomous improvement loop.
