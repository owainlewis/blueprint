# Engineering rules

Copy this starter to your repository root as `AGENTS.md` (with `@AGENTS.md` in `CLAUDE.md` for Claude Code), or to your global harness config (`~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md`, or `~/.gemini/config/GEMINI.md`).

## Engineering

- Keep changes small. Delete unused code instead of leaving unused fallbacks.
- Do not add abstractions or extra files unless the task requires them.
- Verify every change with the repository check command (`./check.sh` or `just check`) before finishing.
- Never skip, weaken, or delete tests, lints, typechecks, or CI gates to get green.
- Push back on weak ideas or over-engineering instead of agreeing.

## Delivery workflow

Before pushing a branch or opening a pull request, read and follow `WORKFLOW.md` in the repository root (or your global `WORKFLOW.md` if the repository does not define one).

## Safety

- Never merge pull requests, bypass branch protection, push directly to the default branch, deploy to production, or message external users without explicit authorization.
- Never commit secrets, tokens, or API keys to files, logs, commits, or pull requests.

## Writing

- Lead with the answer or action. Use plain English and short sentences.
- Report errors as failure, cause, and fix.
- Never invent facts or metrics. State what you could not verify.
