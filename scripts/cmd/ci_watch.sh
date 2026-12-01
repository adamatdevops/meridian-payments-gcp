#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

require_command gh
BRANCH="${1:-$(current_branch)}"
TIMEOUT="${CI_WATCH_TIMEOUT:-900}"
TAIL_LINES="${CI_WATCH_TAIL:-30}"
INTERVAL="${CI_WATCH_INTERVAL:-20}"
SHA="${CI_WATCH_SHA:-$(git rev-parse HEAD)}"
[[ "$TIMEOUT" =~ ^[0-9]+$ && "$INTERVAL" =~ ^[0-9]+$ ]] \
  || die "CI_WATCH_TIMEOUT and CI_WATCH_INTERVAL must be integers"

elapsed=0
while :; do
  runs="$(gh run list --branch "$BRANCH" --commit "$SHA" --limit 20 \
    --json databaseId,workflowName,status,conclusion \
    --jq '.[] | [.databaseId,.workflowName,.status,.conclusion] | @tsv')"
  if [[ -n "$runs" ]] && ! awk -F $'\t' '$3 != "completed"' <<< "$runs" | grep -q .; then
    break
  fi
  (( elapsed < TIMEOUT )) || die "CI did not finish within ${TIMEOUT}s"
  sleep "$INTERVAL"
  elapsed=$((elapsed + INTERVAL))
done

failed="$(awk -F $'\t' '$4 != "success" && $4 != "skipped" && $4 != "neutral"' <<< "$runs")"
if [[ -z "$failed" ]]; then
  echo "==> CI passed for $BRANCH (${SHA:0:7})"
  exit 0
fi

echo "!! CI failed for $BRANCH (${SHA:0:7})" >&2
while IFS=$'\t' read -r id name _ conclusion; do
  echo "--- $name: $conclusion (run $id)"
  gh run view "$id" --log-failed 2>/dev/null | tail -n "$TAIL_LINES" || true
done <<< "$failed"
exit 1
