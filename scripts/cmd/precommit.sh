#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "${1:-}" in
  ""|--staged)
    exec "$SCRIPT_DIR/check.sh" --staged
    ;;
  --all)
    exec "$SCRIPT_DIR/check.sh" --all
    ;;
  *)
    echo "usage: scripts/cmd/precommit.sh [--staged|--all]" >&2
    exit 2
    ;;
esac
