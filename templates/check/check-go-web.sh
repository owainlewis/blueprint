#!/usr/bin/env bash
set -euo pipefail

# Single deterministic check entrypoint for Go repositories (with optional web UI).
# Override WEB_DIR if your frontend lives elsewhere (for example WEB_DIR=internal/web).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

WEB_DIR="${WEB_DIR:-web}"

if ! command -v go >/dev/null 2>&1; then
  echo "go not found in PATH." >&2
  exit 1
fi

# Build and verify frontend assets first so go:embed tests and builds use fresh outputs.
if [ -f "$WEB_DIR/package.json" ]; then
  if ! command -v npm >/dev/null 2>&1 || ! command -v node >/dev/null 2>&1; then
    echo "node and npm are required to check $WEB_DIR." >&2
    exit 1
  fi
  if [ ! -d "$WEB_DIR/node_modules" ]; then
    echo "$WEB_DIR/node_modules not found. Install dependencies first: (cd $WEB_DIR && npm ci)" >&2
    exit 1
  fi
  echo "==> Checking frontend ($WEB_DIR)"
  (
    cd "$WEB_DIR"
    export CI="${CI:-true}"
    has_script() {
      node -e 'const s = require("./package.json").scripts || {}; process.exit(s[process.argv[1]] ? 0 : 1)' "$1"
    }
    if has_script lint; then
      npm run lint
    fi
    if has_script typecheck; then
      npm run typecheck
    fi
    npm test
    npm run build
  )
fi

echo "==> Checking Go formatting (tracked and untracked files)"
unformatted=""
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  go_files=()
  while IFS= read -r -d '' file; do
    if [ -f "$file" ]; then
      go_files+=("$file")
    fi
  done < <(git ls-files -z --cached --others --exclude-standard -- '*.go')
  if [ "${#go_files[@]}" -gt 0 ]; then
    unformatted="$(gofmt -l "${go_files[@]}")"
  fi
else
  unformatted="$(find . -name '*.go' -not -path './.git/*' -not -path './vendor/*' -not -path '*/node_modules/*' -exec gofmt -l {} +)"
fi

if [ -n "$unformatted" ]; then
  echo "Unformatted Go files:" >&2
  echo "$unformatted" >&2
  echo "Run: gofmt -w ." >&2
  exit 1
fi

echo "==> Running go vet"
go vet ./...

echo "==> Running staticcheck"
if ! command -v staticcheck >/dev/null 2>&1; then
  echo "staticcheck not found. Install a pinned version, for example: go install honnef.co/go/tools/cmd/staticcheck@2025.1.1" >&2
  exit 1
fi
staticcheck ./...

echo "==> Running Go tests with race detector"
go test -race ./...

echo "==> Verifying Go build"
go build ./...

echo "==> All checks passed"
