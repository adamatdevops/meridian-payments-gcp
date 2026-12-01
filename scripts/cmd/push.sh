#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

REMOTE="${1:-origin}"
BRANCH="$(current_branch)"

verify_clarifications
refuse_protected_branch
require_remote "$REMOTE"

echo "==> fetching $REMOTE"
git fetch --quiet "$REMOTE"

if git show-ref --verify --quiet "refs/remotes/$REMOTE/$BRANCH"; then
  behind="$(git rev-list --count "HEAD..$REMOTE/$BRANCH")"
  (( behind == 0 )) || die "local branch is $behind commit(s) behind $REMOTE/$BRANCH"
  ahead="$(git rev-list --count "$REMOTE/$BRANCH..HEAD")"
  if (( ahead == 0 )); then
    if [[ "${ALLOW_NOOP:-0}" == 1 ]]; then
      echo "==> $BRANCH is already up to date on $REMOTE"
      exit 0
    fi
    die "nothing to push"
  fi
  git log --oneline "$REMOTE/$BRANCH..HEAD"
  git push "$REMOTE" "refs/heads/$BRANCH:refs/heads/$BRANCH"
else
  echo "==> first push for $BRANCH"
  git push --set-upstream "$REMOTE" "refs/heads/$BRANCH:refs/heads/$BRANCH"
fi
