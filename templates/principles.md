# Repository engineering principles

Customize these four sections to match your repository before running autonomous improvement sessions.

## Product boundaries

State what this repository owns and what stays out of scope.

- **In scope:** Core runtime, CLI, API, and tests owned by this repository.
- **Out of scope:** Unrequested product surfaces, third-party SaaS integrations, and speculative configuration flags.

## Hard invariants

Customize this starter list to match your architecture. Every invariant listed here is non-negotiable on every pull request:

1. `./check.sh` (or `just check`) exits 0 locally and in CI.
2. Never skip, weaken, or delete tests, lints, typechecks, or CI gates to get green.
3. Public CLI flags, HTTP endpoints, config schemas, and database formats remain backwards compatible unless an explicit migration ticket says otherwise.
4. Outbound network calls, subprocesses, and locks use explicit timeouts and context cancellation.
5. Secrets, tokens, and credentials never enter source files, tests, logs, or pull requests.
6. *(If this repo writes local state files)* Persistent file writes use atomic temp-file and rename patterns.

## Anti-fluff gate

Reject any improvement pull request unless it clears all five checks:

1. **Concrete problem:** Names a real bug, security issue, bottleneck, reliability gap, coverage gap, or UX paper cut.
2. **Proportional diff:** Uses the smallest clean edit with no unrelated renames or drive-by formatting.
3. **Net improvement:** Makes the system measurably faster, safer, clearer, or better tested.
4. **Verified proof:** Includes a regression test, before-and-after benchmark, or reproducible verification step.
5. **Independent revertability:** Lands as one squash commit that reverts cleanly with `git revert <merge-sha>`.

## Stop rule

Stop an improvement session when an audit finds no remaining high- or medium-impact work that clears the anti-fluff gate. Shipping zero pull requests is better than shipping one cosmetic pull request.
