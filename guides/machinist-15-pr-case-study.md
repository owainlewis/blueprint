# Machinist 15-PR autonomous RSI case study

This case study records the verified results, failures caught, and lessons learned from running one autonomous goal session against [owainlewis/machinist](https://github.com/owainlewis/machinist), a production Go and React coding-agent job runner, on December 10, 2026.

## Starting setup and safety rails

Before opening pull request 1, the loop completed four setup steps:

1. Verified `just check` passed on `origin/main` (`bc53b96b`).
2. Saved clean baseline backups of the production runner binary (`/usr/local/bin/machinist.baseline`) and SQLite database on the target Linux VM under explicit deployment authorization.
3. Captured baseline per-package Go coverage, web test count (195), installer test count (21), and Vite bundle sizes (`514.17 kB` initial JS, `218.5 kB` fonts).
4. Enforced non-breaking rails: preserve all CLI flags, HTTP/MCP endpoints, config schemas, and database compatibility; squash-merge only when all four CI checks (`Linux checks`, `macOS checks`, `PostgreSQL 16 tests`, and `check`) and external PR review threads pass; deploy only when the live runner has zero active jobs.

## Verified before-and-after results

The run merged 15 small, revertible PRs across all seven targeted pillars with zero post-merge reverts and zero VM rollbacks. Six PRs required pre-merge fix commits from external PR review findings below, with PR `#843` also fixing an untracked-file formatting miss.

| Area | Before | After |
|---|---|---|
| Merged PRs / post-merge reverts | 0 | 15 merged PRs, 0 reverts, 0 VM rollbacks |
| `RunStartedSteps` (2,000 events) | `1,768 us/op` | `22.6 us/op` (78x faster) |
| `ClaimRun` with label filter (200 queued runs) | `9.61 ms/op` | `0.82 ms/op` (11.8x faster) |
| `RunStepAt` (2,000 events) | `118.5 us/op` | `16.0 us/op` (7.4x faster) |
| `ListJobsHTTP` (100 jobs) | `7.81 ms/op`, 16,937 allocs | `1.55 ms/op`, 7,566 allocs (5.05x faster) |
| `UnpostedMessages` (500 tickets) | `88.9 us/op` | `27.4 us/op` (3.25x faster) |
| Web initial JS bundle | `514.17 kB` (`145.11 kB` gzip), Vite warning | `284.66 kB` (`90.45 kB` gzip), down 44.6%, warning gone |
| Embedded web fonts | `218.5 kB` across 7 files | `133.3 kB` across 2 files |
| `cmd/machinist` coverage and runtime | `0.0%`, `3.72s` | `37.1%`, `1.91s` (1.95x faster) |
| `internal/protocol` coverage | `66.1%` | `100.0%` |
| `internal/kuberunner` coverage | `65.8%` | `74.9%` |
| `internal/updater` coverage | `77.5%` | `85.4%` |
| `internal/tickets` coverage | `74.2%` | `80.6%` |
| `internal/dockerrunner` coverage | `76.1%` | `81.0%` |
| Web UI / installer tests | 195 / 21 passing | 201 / 23 passing |
| Prod `http.DefaultClient` and `*parseTime` derefs | Present / 22 derefs | 0 / 0 |

## Three failures that proved the safety rails

### 1. Benchmarks caught a slower SQL rewrite

In PR `#845`, a CTE rewrite in `internal/tickets/stats.go` replaced three correlated subqueries with a single `LEFT JOIN` against pre-aggregated stage totals. It looked cleaner on paper, but before-and-after benchmarks showed SQLite got 12% slower (`3.69 ms/op` to `4.15 ms/op`) due to temporary B-tree materialization. Because of the measure-first rule, the loop reverted `stats.go` before opening the PR and kept only the partial index that delivered the 78x `RunStartedSteps` speedup.

### 2. Operational checks protected live jobs and production config

Two pre-flight checks prevented real incidents:

- During PRs `#837` and `#838`, the runner VM was executing a live job. The deploy script detected active work and deferred restarts cleanly until the job finished instead of killing it.
- Before removing legacy `factory/presets/` aliases, inspecting the separate production config repository (`owainlewis/machinist-config`) revealed that live Cloud Run still used `factory/presets/`, `default_preset`, and `trigger.preset`. Deleting those aliases in Machinist first would have broken Cloud Run startup.

### 3. Post-push checks caught one untracked-file gap and six real edge cases

During the run, local `just check` passed before push, but two blind spots showed up on GitHub:

1. **Untracked file skipped by local `gofmt`:** On PR `#843`, a newly created untracked Go test file slipped past `git ls-files` in the local format check and failed Linux CI until fixed. That is why [check-go-web.sh](../templates/check/check-go-web.sh) checks both tracked and untracked files (`git ls-files --cached --others --exclude-standard`).
2. **Six real edge cases caught by external PR review after push:** Because no local coding review skill was triggered during the run, an independent diff-only PR reviewer on GitHub caught six real bugs before merge:

| PR | Bug caught by diff-only review | Root cause of local blind spot |
|---|---|---|
| **#833** | Repo regex rejected valid dot-prefixed repos like `owner/.github` | Author tests checked standard alphanumeric names only |
| **#834** | `React.lazy` routes lacked an `ErrorBoundary` for rotated chunk hashes across deploys | Local dev never sees deploy-time chunk skew |
| **#835** | Proxy test resolved `nonexistent.invalid` over live DNS | Passed quickly on a connected laptop instead of stubbing DNS |
| **#843** | Cancelled-workspace test passed `/nonexistent-root/cannot-create` | Failed as non-root on macOS, but creates the directory as root in Linux containers |
| **#845** | Partial index dropped SQL `LIKE` filtering on legacy `event_type=''` rows | Benchmark seeded fresh rows instead of upgraded historical data |
| **#846** | Malformed non-null `ended_at` fell back to `now` in elapsed calculation | Test corrupted both `started_at` and `ended_at` together |

## Why this changed our workflow

Every one of those six edge cases came from the same root cause: the same conversation context wrote both the patch and its tests, and pushed without running a fresh-context diff review first. Moving to the baseline setup in [The modern agentic coding workflow](modern-agentic-workflow.md) puts untracked-file formatting into `./check.sh` and puts fresh read-only review directly into [WORKFLOW.md](../templates/WORKFLOW.md) before `git push`.
