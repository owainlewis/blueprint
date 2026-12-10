#!/usr/bin/env bash
set -euo pipefail

# Single deterministic check entrypoint for Python repositories.
# Override MYPY_TARGETS if your modules live in non-default folders (for example MYPY_TARGETS="app tests").

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ -d "$SCRIPT_DIR/.venv/bin" ]; then
  export PATH="$SCRIPT_DIR/.venv/bin:$PATH"
fi

for tool in python3 ruff mypy; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "$tool not found in PATH. Create/activate .venv or install dev dependencies." >&2
    exit 1
  fi
done

if ! python3 -m pytest --version >/dev/null 2>&1; then
  echo "pytest not installed for $(command -v python3)." >&2
  exit 1
fi

echo "==> Checking formatting (Ruff)"
ruff format --check .

echo "==> Running linter (Ruff)"
ruff check .

echo "==> Running typecheck (Mypy)"
if [ -n "${MYPY_TARGETS:-}" ]; then
  # shellcheck disable=SC2086
  mypy $MYPY_TARGETS
elif [ -d src ]; then
  mypy src
else
  mypy .
fi

echo "==> Running tests (Pytest)"
python3 -m pytest -q

echo "==> All checks passed"
