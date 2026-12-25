#!/usr/bin/env bash
# Stand-in for Kargo: copy the image tag from one environment to the next and commit it.
# Argo CD deploys it once the commit is pushed.
# Usage: scripts/promote.sh dev staging, or scripts/promote.sh staging prod
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-} ${2:-}" in
  "dev staging" | "staging prod") ;;
  *) echo "usage: promote.sh dev staging | promote.sh staging prod" >&2; exit 1 ;;
esac

if cmp -s "envs/$1/image.yaml" "envs/$2/image.yaml"; then
  echo "$2 already runs the same image as $1"
  exit 0
fi
cp "envs/$1/image.yaml" "envs/$2/image.yaml"
tag=$(awk '/tag:/ {print $2}' "envs/$2/image.yaml")
git commit --quiet --message "chore($2): promote ${tag:0:7} from $1" -- "envs/$2/image.yaml"
git log -1 --oneline
echo "Now push it: git push"
