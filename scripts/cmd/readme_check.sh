#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/cmd/common.sh
source "$SCRIPT_DIR/common.sh"

[[ -f README.md ]] || die "README.md not found"

echo "==> README headings"
awk '/^#{1,3} / { print }' README.md

echo "==> backticked repository paths that do not exist"
broken=0
# shellcheck disable=SC2016
while IFS= read -r path; do
  path="${path#./}"
  [[ -n "$path" && "$path" != /* && "$path" != '~'* && "$path" != http* ]] || continue
  if [[ "$path" == */* || "$path" == *.md || "$path" == *.yml || "$path" == *.yaml || "$path" == *.toml ]]; then
    if [[ ! -e "$path" ]]; then
      echo "    $path"
      broken=$((broken + 1))
    fi
  fi
done < <(grep -oE '`[^`]+`' README.md | sed 's/^`//; s/`$//' | sort -u || true)

(( broken == 0 )) && echo "    none"
echo "==> recent README commits"
git log -5 --oneline -- README.md || true
