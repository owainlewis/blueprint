# The modern agentic coding workflow

Move routine engineering standards out of coding-process skills and into three plain layers that work across every agent harness and teammate: one executable `./check.sh` script, one tool-agnostic `WORKFLOW.md` referenced by `AGENTS.md`, and a fresh read-only review before opening any pull request. Keep opt-in skills only for upfront decision gates and specialized domain workflows.

## Execution loop vs. decision gates

Splitting every coding step into separate skills solved a real limitation on earlier models that lost track across long tasks. On frontier models, routine coding mechanics belong in executable checks and a short baseline workflow, while opt-in skills stay focused on judgment and coordination.

When teams put routine coding standards inside a stack of process skills instead of the repository itself, four problems appear:

- **Skipped baseline gates.** Auto-routed skills get missed unpredictably, and opt-in skills only fire when named. If your test, format, and review standards live only inside a skill, ordinary code requests skip them.
- **Prose rots faster than code.** Hardcoded flags, directories, and commands inside skill folders drift from the repository until agents follow stale instructions.
- **Unnecessary ceremony on small fixes.** Modern models already know how to read a codebase, write tests, and open a pull request. Small, decided fixes should not require intermediate process documents.
- **Harness lock-in.** Tool-specific skills are invisible to teammates on another agent harness, CI pipelines, and human reviewers.

## Map the delivery loop first

Before writing any agent configuration, map the exact sequence a strong engineer follows to ship one pull request:

```mermaid
flowchart LR
    A["1. Branch and code\nSmallest clean change + tests"] --> B["2. Code mode check\nRun ./check.sh or just check"]
    B -->|Fails| A
    B -->|Exit 0| C["3. Fresh read-only review\nDiff audit + real browser check"]
    C -->|Real bugs found| A
    C -->|Clean| D["4. Open ready PR\nFollow .github/pull_request_template.md"]
    D --> E["5. Watch CI and threads\nMerge only when green and authorized"]
```

## The 3-bucket rule

Place every engineering standard in the lowest, most deterministic layer that can enforce it:

```mermaid
flowchart TD
    B1["Bucket 1: Code mode (./check.sh or just check)\nEverything a machine can enforce deterministically"]
    B2["Bucket 2: Baseline playbook (AGENTS.md + WORKFLOW.md + PR template)\nUniversal execution loop for every code change"]
    B3["Bucket 3: Opt-in skills\nUpfront decision gates, multi-agent coordination, and non-coding rituals"]
    B1 --> B2 --> B3
```

| Bucket | Where it lives | What belongs here |
|---|---|---|
| **1. Code mode** | `./check.sh` or `justfile`, called by CI after dependency install | Formatting including untracked files, lint, static analysis, typecheck, build, unit and race tests, doc link checks |
| **2. Baseline playbook** | `AGENTS.md` (`@AGENTS.md` in `CLAUDE.md`), `WORKFLOW.md`, `principles.md`, and `.github/pull_request_template.md` | Pre-flight steps, real browser checks for UI changes, fresh read-only diff review, PR description format, CI thread resolution |
| **3. Opt-in skills** | `skills/` directory | Upfront human decision gates and coordination (such as Blueprint's [`/spec`](../skills/spec/SKILL.md), [`/architecture-review`](../skills/architecture-review/SKILL.md), [`/plan`](../skills/plan/SKILL.md), and [`/codex-issue-coordinator`](../skills/codex-issue-coordinator/SKILL.md)), plus occasional non-coding rituals |

This extends Blueprint's [verification guide](verification.md) and the ordinary-change rule in [AGENTS.md](../AGENTS.md): coding, debugging, and verification are baseline habits, not separate skills you have to remember to invoke.

## Why code mode beats prose checklists

Telling an agent in prose to "run format, lint, typecheck, and tests until green" forces it to guess multiple commands, spend extra tool calls, and occasionally skip a check.

Replacing that prose with one executable entrypoint (`./check.sh` or `just check`) gives every agent, human, and CI job one deterministic exit code:

1. **Local green matches CI green.** Keep toolchain setup and cached dependency installation in CI, then call `./check.sh` from your workflow (see [Set up verification](verification.md#2-ci-runs-the-same-checks)). Keep heavy external-service matrix jobs (such as PostgreSQL containers) in dedicated CI jobs rather than blocking fast local runs.
2. **Untracked files stay formatted.** Check formatting with `git ls-files --cached --others --exclude-standard` (or `find` outside git) so brand-new test files cannot slip past local checks and fail Linux CI.
3. **Benchmarks catch bad instincts.** Keep noisy microbenchmarks out of CI `./check.sh`, and run targeted before-and-after benchmarks locally whenever editing a hot path so regressions get reverted before a pull request is opened.

See ready-to-use scripts in [templates/check/](../templates/README.md#check-scripts) and the generator prompt in [generate-check.md](../templates/prompts/generate-check.md).

## Why fresh read-only review beats same-context self-review

Tests only verify the cases the author remembered to test. Asking the same conversation window that wrote a patch to "review its own diff" suffers from confirmation bias because that context already holds every justification for why the patch is right.

Before pushing, launch a **fresh read-only reviewer**, either a fresh subagent or a separate CLI such as `codex exec` or `claude -p`, matching Blueprint's [`/review`](../skills/review/SKILL.md) pattern. Pass only the branch diff (plus any uncommitted files), `AGENTS.md`, and `principles.md`. Never pass the author's prior reasoning.

Have the fresh reviewer hunt for five classes of real bugs:

1. Boundary, null, empty, or malformed inputs.
2. Security and trust boundaries (auth, authorization, injection, path traversal, secrets).
3. Backwards compatibility with existing data, configs, public contracts, and deploy-time asset skew.
4. Test validity and hermeticity (whether new tests fail if the fix is reverted; no live network/DNS, fixed sleeps, or OS/root assumptions).
5. Concurrency races, missing timeouts or cancellation, resource leaks, and non-atomic state writes.

During the [Machinist 15-PR case study](machinist-15-pr-case-study.md), local pre-push review was skipped and external PR review caught six real edge cases **after push**. Moving that exact read-only review into [WORKFLOW.md](../templates/WORKFLOW.md) before `git push` catches those failures locally before waiting on CI and PR round-trips. See the standalone prompt in [fresh-review.md](../templates/prompts/fresh-review.md).

## Run the 10-minute skill deletion audit

Open your skills directory and test every skill against four questions:

1. **Can a script or CI enforce this?** Move it into `./check.sh` and delete the skill.
2. **Is this just a document or PR shape?** Move it into `.github/pull_request_template.md` or an issue template and delete the skill.
3. **Is this a universal coding step every PR needs?** Put it in [WORKFLOW.md](../templates/WORKFLOW.md) and delete the skill.
4. **Is this an upfront decision gate, multi-agent coordinator, or rare non-coding ritual?** Keep it as an opt-in skill.

## Adopt this setup

Start from the copy-paste starter kit in [templates/](../templates/README.md):

1. Add [templates/AGENTS.md](../templates/AGENTS.md) to your global or repo agent rules (add `@AGENTS.md` in `CLAUDE.md` for Claude Code, or copy into `~/.gemini/config/GEMINI.md` for Gemini/Antigravity).
2. Copy [templates/WORKFLOW.md](../templates/WORKFLOW.md) as your single delivery playbook.
3. Copy a script from [templates/check/](../templates/README.md#check-scripts) to `./check.sh` and copy [templates/PULL_REQUEST_TEMPLATE.md](../templates/PULL_REQUEST_TEMPLATE.md) to `.github/pull_request_template.md`.
