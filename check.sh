#!/usr/bin/env bash
# All checks for this repo. Used by the agent (before finish.py) and by CI (agent-pr.yml).
# Runs every check, even if an earlier one fails, then fails at the end if any failed.
set -uo pipefail
cd "$(dirname "$0")"

failed=()
check() {                     # check "<name>" <command...>
  echo "== $1"
  if "${@:2}"; then echo "-- $1: OK"; else echo "-- $1: FAILED"; failed+=("$1"); fi
}

check "Rust: format" cargo fmt --check
check "Rust: lint"   cargo clippy --workspace --all-targets -- -D warnings
check "Rust: tests"  cargo test --workspace --no-fail-fast

# Later, e.g. a frontend in ./frontend:
# check "Frontend" bash -c 'cd frontend && npm ci && npm run lint && npm test'

echo
if [ ${#failed[@]} -eq 0 ]; then
  echo "== All checks passed"
else
  echo "== FAILED: ${failed[*]}"
  exit 1
fi
