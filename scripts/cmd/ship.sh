#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

CHECK=0
SUBJECT=""
REMOTE="origin"
BASE="$(default_branch)"
ADD=()

while (( $# )); do
  case "$1" in
    --check)
      CHECK=1
      shift
      ;;
    --add)
      [[ -n "${2:-}" ]] || die "--add requires a path"
      ADD+=("$2")
      shift 2
      ;;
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
    -*)
      die "unknown option: $1"
      ;;
    *)
      [[ -z "$SUBJECT" ]] || die "provide one quoted commit subject"
      SUBJECT="$1"
      shift
      ;;
  esac
done

verify_clarifications
refuse_protected_branch
for path in "${ADD[@]}"; do
  [[ -e "$path" ]] || die "path does not exist: $path"
  [[ "$path" != CLARIFICATIONS.md && "$path" != */CLARIFICATIONS.md ]] \
    || die "CLARIFICATIONS.md is immutable"
done

echo "==> branch: $(current_branch)"
echo "==> base:   $BASE"
echo "==> remote: $REMOTE"
if (( ${#ADD[@]} > 0 )); then
  echo "==> explicit paths to stage:"
  printf '    %s\n' "${ADD[@]}"
fi
[[ -n "$SUBJECT" ]] && echo "==> commit subject: $SUBJECT"

if (( CHECK )); then
  echo "==> check only; no files staged, committed, pushed, or merged"
  exit 0
fi

require_command gh
require_remote "$REMOTE"

if (( ${#ADD[@]} > 0 )); then
  git add -- "${ADD[@]}"
fi

if ! git diff --cached --quiet; then
  [[ -n "$SUBJECT" ]] || die "staged changes require a commit subject"
  "$SCRIPT_DIR/commit.sh" "$SUBJECT"
fi

git diff --quiet || die "unstaged tracked changes remain; refusing to open a PR"
"$SCRIPT_DIR/pr.sh" --remote "$REMOTE" --base "$BASE"
