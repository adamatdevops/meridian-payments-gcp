#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

require_command codex

# Keep the project safety contract explicit even if user-level Codex settings change.
exec codex \
  -C "$REPO_ROOT" \
  --sandbox workspace-write \
  --ask-for-approval on-request \
  --no-alt-screen \
  "$@"
