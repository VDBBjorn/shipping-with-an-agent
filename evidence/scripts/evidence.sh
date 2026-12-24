#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 || ! -d "${1:-}" ]]; then
  echo "usage: scripts/evidence.sh <folder with screenshots and videos> <pull request number or URL>" >&2
  exit 64
fi
source_folder=$1
pr=$2

if ! gh pr-artifact --help >/dev/null 2>&1; then
  echo "evidence: install the GitHub CLI extension first: gh extension install github/gh-pr-artifact" >&2
  exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

attachments=()
while IFS= read -r file; do
  name=$(basename "$file" | tr -c 'A-Za-z0-9._\n-' '-')
  cp "$file" "$work/$name"
  attachments+=(--attach "$work/$name")
  printf '## %s\n\n![%s](./%s)\n\n' "${name%.*}" "${name%.*}" "$name" >>"$work/report.md"
done < <(find "$source_folder" -maxdepth 1 -type f \
  \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.gif' -o -iname '*.webp' \
  -o -iname '*.webm' -o -iname '*.mp4' -o -iname '*.mov' \) | sort)

if [[ ${#attachments[@]} -eq 0 ]]; then
  echo "evidence: no screenshots or videos in $source_folder" >&2
  exit 1
fi

if ! result=$(gh pr-artifact publish "$pr" --name Verification --body-file "$work/report.md" "${attachments[@]}"); then
  echo "evidence: not everything was published: $result" >&2
  exit 1
fi
gh pr-artifact view "$pr" "$(cut -f2 <<<"$result")" --json url -q .url
