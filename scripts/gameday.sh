#!/usr/bin/env bash
# Run each experiment in chaos/experiments against staging under steady traffic,
# and write what users would have noticed to docs/gamedays/. Takes about 8 minutes.
set -euo pipefail
cd "$(dirname "$0")/.."
k() { kubectl --context kind-gitops "$@"; }
trap 'k -n staging delete podchaos,networkchaos,stresschaos gameday --ignore-not-found >/dev/null 2>&1' EXIT

out="docs/gamedays/$(date +%F).md"
tag=$(awk '/tag:/ {print substr($2, 1, 7)}' envs/staging/image.yaml)
{
  echo "# Game day, $(date '+%-d %B %Y')"
  echo
  echo "Staging, app version \`$tag\`, 20 requests a second for 90 seconds per experiment."
  echo "The target is 99.5% success, with 95% of requests under 300 ms."
  echo
  echo "| Experiment | Requests | Failed | Success | p95 | Failures lasted | Target met |"
  echo "|---|---|---|---|---|---|---|"
} >"$out"

run() { # name, experiment file (none for the baseline)
  echo "$(date +%T) $1"
  k -n staging wait --for=condition=ready pod --all --timeout=90s >/dev/null
  scripts/load.sh staging 90s 20 >/dev/null
  k -n monitoring wait --for=condition=ready pod -l job-name=load-staging --timeout=60s >/dev/null
  sleep 25
  [[ -n ${2:-} ]] && k apply -f "$2" >/dev/null
  k -n monitoring wait --for=condition=complete job/load-staging --timeout=150s >/dev/null
  k -n monitoring logs job/load-staging | python3 scripts/gameday_row.py "$1" | tee -a "$out"
  [[ -z ${2:-} ]] || k delete -f "$2" --timeout=60s >/dev/null
}

run "Nothing broken (baseline)"
for file in chaos/experiments/*.yaml; do
  name=$(basename "$file" .yaml | sed -E "s/^[0-9]+-//; s/-/ /g; s/redis/Redis/; s/cpu/CPU/")
  run "$(tr '[:lower:]' '[:upper:]' <<<"${name:0:1}")${name:1}" "$file"
done
echo "Wrote $out"
