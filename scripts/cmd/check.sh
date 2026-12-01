#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

MODE="${1:---all}"
[[ "$MODE" == "--all" || "$MODE" == "--staged" ]] \
  || die "usage: scripts/cmd/check.sh [--all|--staged]"

verify_clarifications

echo "==> Git whitespace checks"
git diff --check -- . ':(exclude)AI-LOG.md'
git diff --cached --check -- . ':(exclude)AI-LOG.md'

echo "==> Bash syntax"
while IFS= read -r script; do
  bash -n "$script"
done < <(find scripts/cmd -type f -name '*.sh' -print | sort)

if command -v shellcheck >/dev/null 2>&1; then
  echo "==> ShellCheck"
  shellcheck scripts/cmd/*.sh
else
  echo "==> ShellCheck skipped: shellcheck is not installed"
fi

if command -v pre-commit >/dev/null 2>&1 && [[ -s .pre-commit-config.yaml ]]; then
  echo "==> pre-commit ($MODE)"
  if [[ "$MODE" == "--all" ]]; then
    pre-commit run --all-files --show-diff-on-failure
  else
    staged=()
    while IFS= read -r -d '' file; do
      staged+=("$file")
    done < <(git diff --cached --name-only --diff-filter=ACMR -z)
    (( ${#staged[@]} > 0 )) || die "nothing staged"
    pre-commit run --files "${staged[@]}" --show-diff-on-failure
  fi
else
  echo "==> pre-commit skipped: unavailable or not configured"
fi

echo "==> checks passed"
