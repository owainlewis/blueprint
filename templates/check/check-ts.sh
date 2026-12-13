#!/usr/bin/env bash
set -euo pipefail

# Single deterministic check entrypoint for TypeScript/Node repositories.
# Copy into the repo root or package directory. Swap npm for pnpm, yarn, or bun if used.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

export CI="${CI:-true}"

for tool in node npm npx; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "$tool not found in PATH." >&2
    exit 1
  fi
done

if [ ! -f package.json ]; then
  echo "package.json not found in $SCRIPT_DIR" >&2
  exit 1
fi

has_node_modules() {
  local dir="$SCRIPT_DIR"
  while true; do
    if [ -d "$dir/node_modules" ]; then
      return 0
    fi
    if [ "$dir" = "/" ]; then
      return 1
    fi
    dir="$(dirname "$dir")"
  done
}

if ! has_node_modules; then
  echo "node_modules not found in $SCRIPT_DIR or parent directories. Install dependencies first (for example: npm ci)." >&2
  exit 1
fi

has_script() {
  node -e 'const s = require("./package.json").scripts || {}; process.exit(s[process.argv[1]] ? 0 : 1)' "$1"
}

echo "==> Checking formatting"
if has_script format:check; then
  npm run format:check
elif npx --no-install biome --version >/dev/null 2>&1; then
  npx --no-install biome check .
elif npx --no-install prettier --version >/dev/null 2>&1; then
  npx --no-install prettier --check .
else
  echo "No formatter configured. Add a 'format:check' script (or install biome/prettier)." >&2
  exit 1
fi

echo "==> Running lint"
if has_script lint; then
  npm run lint
else
  echo "Missing 'lint' script in package.json." >&2
  exit 1
fi

echo "==> Running TypeScript typecheck"
if has_script typecheck; then
  npm run typecheck
else
  # For project-reference tsconfig.json files ("files": []), use `tsc -b --noEmit` in a `typecheck` script.
  npx --no-install tsc --noEmit
fi

echo "==> Running tests"
npm test

if has_script build; then
  echo "==> Running production build"
  npm run build
fi

echo "==> All checks passed"
