#!/usr/bin/env bash
# Stand-in for Argo CD: make one environment match its files in envs/.
# Usage: scripts/deploy.sh dev|staging|prod [extra helm flags]
set -euo pipefail
cd "$(dirname "$0")/.."
env=${1:?usage: deploy.sh dev|staging|prod}
shift
[[ $env =~ ^(dev|staging|prod)$ ]] || { echo "Unknown environment: $env" >&2; exit 1; }

helm --kube-context kind-gitops upgrade --install shortener charts/shortener \
  --namespace "$env" --values "envs/$env/values.yaml" --values "envs/$env/image.yaml" \
  --timeout 3m "$@" >/dev/null

# Follow the release until it finishes, is undone, or needs a person.
status='{.metadata.generation} {.status.observedGeneration} {.status.phase} {.status.message}'
last=""
for _ in {1..150}; do
  read -r want seen phase message < <(kubectl --context kind-gitops -n "$env" \
    get rollout shortener -o jsonpath="$status"; echo) || true
  if [[ $want == "$seen" ]]; then
    [[ "$phase $message" == "$last" ]] || echo "$(date +%T) $env: $phase $message"
    last="$phase $message"
    case $phase in
      Healthy) exit 0 ;;
      Degraded) exit 1 ;;
      Paused) [[ $message == *nconclusive* ]] && exit 2 ;;
    esac
  fi
  sleep 2
done
echo "Gave up waiting for $env" >&2
exit 1
