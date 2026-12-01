#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

REMOTE="${REMOTE:-origin}"
BASE="$(default_branch)"
UPDATE=0
[[ "${1:-}" == "--update" ]] && UPDATE=1
[[ -z "${1:-}" || "$UPDATE" == 1 ]] \
  || die "usage: scripts/cmd/sync.sh [--update]"

require_remote "$REMOTE"
git fetch --prune "$REMOTE"

git show-ref --verify --quiet "refs/remotes/$REMOTE/$BASE" \
  || die "remote base branch not found: $REMOTE/$BASE"

if git show-ref --verify --quiet "refs/heads/$BASE"; then
  behind="$(git rev-list --count "$BASE..$REMOTE/$BASE")"
  ahead="$(git rev-list --count "$REMOTE/$BASE..$BASE")"
  echo "==> $BASE is $behind behind and $ahead ahead of $REMOTE/$BASE"
else
  echo "==> local $BASE branch does not exist"
fi

if (( UPDATE )); then
  [[ "$(current_branch)" == "$BASE" ]] || die "--update requires checking out $BASE first"
  if ! git diff --quiet || ! git diff --cached --quiet; then
    die "working tree must be clean"
  fi
  echo "==> fast-forwarding $BASE; no branches will be deleted"
  git merge --ff-only "$REMOTE/$BASE"
else
  echo "==> fetched only; use --update explicitly to fast-forward the checked-out base branch"
fi
