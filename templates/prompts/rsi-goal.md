# Prompt: Goal-driven recursive self-improvement (RSI) loop

Copy, fill in the bracketed placeholders, and paste into a long-running autonomous agent session (or your harness's goal mode) inside a repository that already has `./check.sh` (or `just check`), `WORKFLOW.md`, and `principles.md`.

```text
Improve [REPO_NAME] across eight pillars: reliability, security, performance, testing, quality, onboarding, docs, and UX. Work autonomously in small, focused pull requests.

Authority:
- Let `<default-branch>` be `[origin/main]`.
- You may create branches from `<default-branch>`, push branches, and open pull requests labeled `CODE_IMPROVEMENT`.
- Merge policy: [LEAVE PRS OPEN FOR HUMAN REVIEW | SQUASH-MERGE ONLY WHEN ALL REQUIRED CI CHECKS, BRANCH PROTECTION, AND AN INDEPENDENT/EXTERNAL PR REVIEW PASS WITH ALL THREADS RESOLVED].
- Never push directly to `<default-branch>`, never force-push `<default-branch>`, never bypass branch protection, never merge your own PR without required review, never run destructive migrations or delete data, and never deploy to production unless a separate deployment runbook and rollback plan are explicitly authorized.

Hard safety rails:
- Follow `principles.md` (product boundaries, hard invariants, anti-fluff gate, and stop rule).
- Never skip, weaken, or delete tests, lints, typechecks, or CI gates to get green.
- Preserve all public CLI flags, HTTP/API endpoints, config schemas, and database compatibility. Log breaking improvements for human review instead of shipping them.
- Keep every pull request focused on one improvement so one `git revert <merge-sha>` cleanly undoes it.
- Circuit breakers: allow at most 2 fix attempts per PR before closing it and moving on. Stop the entire session when [15] PRs are opened (whether merged or left open for review), when no high- or medium-impact work clears the anti-fluff gate, or immediately after 2 consecutive failed or abandoned PRs.

Setup before PR 1:
1. Fetch `<default-branch>` and confirm `[./check.sh | just check]` exits 0.
2. Ensure the `CODE_IMPROVEMENT` GitHub label exists (`gh label create CODE_IMPROVEMENT --color 0E8A16 --description "Autonomous codebase improvement" 2>/dev/null || true`).
3. Record baseline metrics: test coverage on key modules, test runtime, bundle size (if applicable), and hot-path benchmarks.
4. Audit all eight pillars and build a prioritized backlog.

Per-iteration loop:
1. Sync with `<default-branch>` and cut `code-improvement/<pillar>-<slug>`.
2. Pick the highest-impact, lowest-risk item, rotating across pillars.
3. Measure before editing whenever touching performance or coverage.
4. Implement the minimal fix plus regression tests or targeted benchmarks. Keep performance edits only when after-benchmarks beat before-benchmarks.
5. Run `[./check.sh | just check]` plus repeated or race-enabled tests on touched modules until green.
6. Run a fresh read-only review following `WORKFLOW.md` (P1 = blocks merge, P2 = fix before merge). Fix every confirmed P1 and P2 finding and re-run checks.
7. Open a pull request labeled `CODE_IMPROVEMENT` following `.github/pull_request_template.md`, including pillar, before/after metrics, verification commands, and `git revert <merge-sha>`.
8. Watch CI checks and review threads until green (max 2 fix attempts per PR; close and move on if still failing).

Final report:
- Table of every PR with merge commit SHA (or PR link if left open), pillar, summary, and verified before/after numbers.
- Ordered per-PR revert commands (`git revert <merge-sha>`, newest first) rather than a commit range.
- Deferred breaking or architectural items for human tickets.
```
