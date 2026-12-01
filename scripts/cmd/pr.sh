#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

REMOTE="origin"
BASE="$(default_branch)"
while (( $# )); do
  case "$1" in
    --remote)
      [[ -n "${2:-}" ]] || die "--remote requires a name"
      REMOTE="$2"
      shift 2
      ;;
    --base)
      [[ -n "${2:-}" ]] || die "--base requires a branch"
      BASE="$2"
      shift 2
      ;;
    *)
      die "usage: scripts/cmd/pr.sh [--remote name] [--base branch]"
      ;;
  esac
done

require_command gh
require_remote "$REMOTE"
verify_clarifications
refuse_protected_branch
git diff --quiet || die "tracked working-tree changes must be committed first"
git diff --cached --quiet || die "staged changes must be committed first"

ALLOW_NOOP=1 "$SCRIPT_DIR/push.sh" "$REMOTE"

BRANCH="$(current_branch)"
if url="$(gh pr view "$BRANCH" --json url --jq .url 2>/dev/null)"; then
  echo "==> PR already open: $url"
else
  echo "==> opening PR against $BASE; merging remains manual"
  gh pr create --base "$BASE" --head "$BRANCH" --fill
fi
