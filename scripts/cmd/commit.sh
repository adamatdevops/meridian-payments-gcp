#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

SUBJECT="${1:-}"
BODY="${2:-}"
[[ -n "$SUBJECT" ]] || die 'usage: scripts/cmd/commit.sh "type(scope): subject" [body]'

require_identity
git diff --cached --quiet && die "nothing staged; stage explicit paths first"

"$SCRIPT_DIR/check.sh" --staged

echo "==> branch:   $(current_branch)"
echo "==> identity: $(git config user.name) <$(git config user.email)>"
echo "==> staged changes:"
git diff --cached --stat

args=(-m "$SUBJECT")
[[ -n "$BODY" ]] && args+=(-m "$BODY")
git commit "${args[@]}"
