# Prompt: Generate a single check entrypoint

Copy and paste this prompt in any repository to replace scattered lint, test, and build instructions with one executable check script wired into CI.

```text
Inspect this repository's language toolchain, existing test/lint/build commands, and CI workflows under `.github/workflows/`.

1. Create a single executable `./check.sh` (or add a `check` recipe to the existing `justfile`) that runs every fast, deterministic check in fail-fast order:
   - Frontend or generated-asset build before backend tests when backend builds embed those assets.
   - Formatting checks covering both tracked and untracked source files while respecting `.gitignore`.
   - Linting and static analysis.
   - Typechecking and compilation/build.
   - Unit and race tests (with `CI=true` so watch-mode test runners exit cleanly).
   - Documentation or link verification if the repo already tracks those checks.
2. Keep `./check.sh` offline-friendly and portable across macOS and Linux with `set -euo pipefail` and clear error messages when a required tool or dependency directory is missing. Do not install dependencies inside `./check.sh`.
3. Keep noisy microbenchmarks out of `./check.sh`, and keep heavy external-service or multi-OS matrix jobs (for example PostgreSQL containers) in dedicated CI jobs.
4. Update `.github/workflows/` so CI installs toolchains and cached dependencies first, then calls `./check.sh` (or `just check`) instead of duplicating separate check steps.
5. Run the new entrypoint locally until it exits 0.
6. Summarize every check included and any tool prerequisites needed on a fresh machine.
```
