#!/usr/bin/env bash
# Stand-in for Argo CD: make one environment match its files in envs/.
# Usage: scripts/deploy.sh dev|staging|prod
set -euo pipefail
cd "$(dirname "$0")/.."
env=${1:?usage: deploy.sh dev|staging|prod}
[[ $env =~ ^(dev|staging|prod)$ ]] || { echo "Unknown environment: $env" >&2; exit 1; }

helm --kube-context kind-gitops upgrade --install shortener charts/shortener \
  --namespace "$env" --values "envs/$env/values.yaml" --values "envs/$env/image.yaml" \
  --rollback-on-failure --timeout 3m
