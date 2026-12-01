#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

require_command gh
REF="${1:-$(current_branch)}"
if [[ "$REF" =~ ^[0-9]+$ ]]; then
  REF="$(gh pr view "$REF" --json headRefName --jq .headRefName)"
fi

echo "==> latest workflow runs for $REF"
runs="$(gh run list --branch "$REF" --limit 30 \
  --json databaseId,workflowName,status,conclusion,headSha,createdAt \
  --jq 'group_by(.workflowName) | map(max_by(.createdAt)) | .[] | [.databaseId,.workflowName,.status,.conclusion,.headSha[0:7]] | @tsv')"
[[ -n "$runs" ]] || die "no workflow runs found for $REF"

result=0
while IFS=$'\t' read -r id name status conclusion sha; do
  echo "$name ($sha): ${conclusion:-$status}"
  gh run view "$id" --json jobs --jq '.jobs[] | "  - \(.name): \(.conclusion // .status)"'
  if [[ "$status" != completed ]]; then
    (( result == 1 )) || result=2
  elif [[ "$conclusion" != success && "$conclusion" != skipped && "$conclusion" != neutral ]]; then
    result=1
  fi
done <<< "$runs"
exit "$result"
