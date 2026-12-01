#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

echo "==> repository"
echo "branch: $(current_branch)"
echo "head:   $(git log -1 --oneline)"
if git remote get-url origin >/dev/null 2>&1; then
  echo "origin: $(git remote get-url origin)"
else
  echo "origin: not configured"
fi

echo "==> governance"
verify_clarifications
echo "clarifications: immutable commit verified"
[[ -s AI-LOG.md ]] && echo "AI transcript: present" || echo "AI transcript: missing or empty"
[[ -s .workspace/TIMELOG.md ]] && echo "time log: present" || echo "time log: missing or empty"

echo "==> working tree"
git status --short
