# Goal-driven recursive self-improvement loops

Once a repository has deterministic checks (`./check.sh` or `just check`) and a clear delivery playbook (`WORKFLOW.md`), you can run a bounded autonomous goal session that systematically improves code across reliability, security, performance, testing, quality, onboarding, docs, and UX in small revertible pull requests.

## Why open-ended improvement prompts fail

Telling an agent to "improve this codebase" produces two predictable failures:

- **Cosmetic churn.** Endless renames, comment rewrites, and premature abstractions that create merge conflicts without helping users.
- **Unverified regressions.** Rewrites that look cleaner on paper but slow down queries or break live production compatibility.

Autonomous Recursive Self-Improvement (RSI) works only when you encode engineering taste, proof requirements, and stop rules before starting the loop.

## How to set up any repository for RSI

Set up these five repository files once so any agent harness can run bounded RSI loops without relying on coding skills:

1. **Deterministic check entrypoint (`./check.sh` or `Justfile` `check`):** One command that runs formatting (including untracked files), lint, static analysis, typecheck, build, and tests, wired into CI after dependency install. Start from [templates/check/](../templates/README.md#check-scripts) or [generate-check.md](../templates/prompts/generate-check.md).
2. **Delivery playbook (`WORKFLOW.md`) wired from `AGENTS.md`:** Copy [templates/WORKFLOW.md](../templates/WORKFLOW.md) and reference it from `AGENTS.md` (with `@AGENTS.md` in `CLAUDE.md`) so every PR runs code mode, real browser checks for UI edits, and a fresh read-only diff review before `git push`.
3. **Repository constitution (`principles.md`):** Copy [templates/principles.md](../templates/principles.md) to define product boundaries, hard invariants, the 5-part anti-fluff gate, and the stop rule.
4. **Pull request template (`.github/pull_request_template.md`):** Copy [templates/PULL_REQUEST_TEMPLATE.md](../templates/PULL_REQUEST_TEMPLATE.md) so every PR reports verification proof, unverified gaps, and rollback risk.
5. **RSI runbook (`RSI.md`) or scheduled automation:** Save a repo-specific version of [templates/prompts/rsi-goal.md](../templates/prompts/rsi-goal.md) in the repo (or as a scheduled headless automation) with explicit merge authority, pillar rotation, and a consecutive-failure circuit breaker.

## Step 1: Write the repository constitution

Put your engineering bar in git inside `principles.md` before running a goal loop. Start from [templates/principles.md](../templates/principles.md) and define four short sections:

1. **Product boundaries.** State what the system is and what is explicitly out of scope so the agent never invents unwanted features.
2. **Hard invariants.** List non-negotiable rules such as green `./check.sh`, never weakening tests or linters to go green, preserved public APIs, explicit timeouts, and zero secrets in code or logs.
3. **The anti-fluff gate.** Require every pull request to satisfy all five criteria:
   - Concrete problem: a specific bug, bottleneck, coverage gap, or UX paper cut.
   - Proportional diff: the smallest clean fix with zero drive-by edits.
   - Net improvement: measurably faster, safer, clearer, or better tested.
   - Verified proof: a regression test or before-and-after benchmark.
   - Independent revertability: one squash commit that reverts cleanly with `git revert <merge-sha>`.
4. **The stop rule.** Stop when an audit finds no remaining high- or medium-impact work that clears the anti-fluff gate. Shipping zero pull requests beats shipping one fluff pull request.

## Step 2: Structure the goal prompt

```mermaid
flowchart LR
    S["Setup\nBaseline metrics + label check"] --> P["Pick pillar\nRotate across 8 pillars"]
    P --> M["Measure and fix\nMinimal change + tests"]
    M --> C["Code mode + review\n./check.sh + fresh read-only review"]
    C --> PR["Small PR + CI\nOpen PR + watch CI and review"]
    PR -->|Next backlog item| P
    PR -->|Cap, stop rule, or 2 failed PRs| R["Final report\nReceipts + per-PR revert commands"]
```

Paste the prompt from [templates/prompts/rsi-goal.md](../templates/prompts/rsi-goal.md) into a long-running autonomous session (or your agent harness's goal mode). Include six explicit parts:

1. **Ranked pillars with rotation.** Rotate across reliability, security, performance, testing, quality, onboarding, docs, and UX so the agent does not camp on easy cleanups.
2. **Explicit authority and hard safety rails.** Default to opening pull requests for human review. Only allow autonomous squash-merges when the repo enforces CI plus independent PR review and branch protection, and forbid bypassing branch protection, pushing directly to the default branch, breaking schemas or CLI flags, or running destructive migrations.
3. **Measure-before-change rule.** Record baseline coverage, test runtime, bundle size, and hot-path benchmarks before pull request 1. Keep performance edits only when after-benchmarks beat before-benchmarks.
4. **Small revertible pull requests.** Ship one focused improvement per squash-merged PR and record an ordered per-PR `git revert <merge-sha>` list (never a blind `A..B` range revert that could undo unrelated commits merged to the default branch).
5. **Separate deployment authority.** Following [AGENTS.md](../AGENTS.md), merge authority never implies deployment authority. Keep production deploys out of the default RSI loop; only add live deploy steps when you explicitly authorize them with baseline backups, an idle-job check, health and log verification, and automatic rollback.
6. **Hard circuit breakers.** Cap total PRs (for example, 15 to 20), cap fix attempts per PR (for example, 2 attempts before closing and moving on), and stop the whole session immediately after 2 consecutive failed or abandoned PRs or when remaining work no longer clears the anti-fluff gate.

## Step 3: Know what stays human-owned

Autonomous RSI handles non-breaking engineering debt well, but three decisions stay with a human engineer:

1. **Breaking migrations.** Deleting legacy config keys or API aliases requires verifying every live production deployment first.
2. **Product scope changes.** New product surfaces and architectural boundaries require explicit design review.
3. **Deciding when to stop.** Even before hitting a PR cap, stop once remaining work turns into file-shuffling refactors.

## Step 4: Graduate to continuous scheduled RSI

Once a team trusts ad-hoc goal sessions, move to steady-state maintenance:

1. **Run one focused RSI PR per scheduled tick.** Trigger a nightly or twice-daily headless job instead of marathon loops so every change passes CI and review cleanly.
2. **Enforce `principles.md` in automated PR review.** Feed the repository's `principles.md` into your review gate so fluff PRs or unmeasured performance claims fail automatically.
3. **Add a consecutive-failure circuit breaker.** Pause the schedule automatically after N consecutive failed or rejected runs so a broken baseline never spams pull requests.

Read the verified numbers and honest failures from a real 15-PR run in the [Machinist 15-PR case study](machinist-15-pr-case-study.md).
