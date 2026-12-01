#!/usr/bin/env bash

# Shared, side-effect-free helpers for scripts/cmd.

CMD_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$CMD_DIR/../.." && pwd)"
CLARIFICATIONS_COMMIT="d6f56e1b547258f25cf944c2a407b01f58856c50"

die() {
  printf '!! %s\n' "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

current_branch() {
  git symbolic-ref --quiet --short HEAD || die "detached HEAD is not supported"
}

default_branch() {
  if [[ -n "${BASE_BRANCH:-}" ]]; then
    printf '%s\n' "$BASE_BRANCH"
  elif git symbolic-ref --quiet --short refs/remotes/origin/HEAD >/dev/null 2>&1; then
    git symbolic-ref --quiet --short refs/remotes/origin/HEAD | sed 's#^origin/##'
  else
    printf '%s\n' main
  fi
}

require_remote() {
  local remote="${1:-origin}"
  git remote get-url "$remote" >/dev/null 2>&1 || die "Git remote '$remote' is not configured"
}

require_identity() {
  local name email
  name="$(git config user.name || true)"
  email="$(git config user.email || true)"
  [[ -n "$name" && -n "$email" ]] || die "Git user.name and user.email must be configured"
}

verify_clarifications() {
  git cat-file -e "$CLARIFICATIONS_COMMIT^{commit}" 2>/dev/null \
    || die "required clarifications commit is missing: $CLARIFICATIONS_COMMIT"
  git merge-base --is-ancestor "$CLARIFICATIONS_COMMIT" HEAD \
    || die "clarifications commit is not an ancestor of HEAD"
  git show "$CLARIFICATIONS_COMMIT:CLARIFICATIONS.md" | cmp -s - "$REPO_ROOT/CLARIFICATIONS.md" \
    || die "CLARIFICATIONS.md differs from its approved immutable commit"
}

refuse_protected_branch() {
  local branch base
  branch="$(current_branch)"
  base="$(default_branch)"
  [[ "$branch" != "$base" && "$branch" != main && "$branch" != master ]] \
    || die "refusing direct delivery from protected branch '$branch'"
}

cd "$REPO_ROOT" || die "cannot enter repository root: $REPO_ROOT"
