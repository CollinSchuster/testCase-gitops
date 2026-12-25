#!/usr/bin/env bash
# Create the local cluster and the add-ons every environment needs. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")/.."

METRICS_SERVER_CHART=3.14.0

if ! kind get clusters 2>/dev/null | grep -qx gitops; then
  kind create cluster --config cluster/kind.yaml --wait 120s
fi

# Reports CPU and memory use, which autoscaling needs.
# kind's node certificates are self-signed, hence --kubelet-insecure-tls.
helm --kube-context kind-gitops upgrade --install metrics-server metrics-server \
  --repo https://kubernetes-sigs.github.io/metrics-server/ --version "$METRICS_SERVER_CHART" \
  --namespace kube-system --set 'args={--kubelet-insecure-tls}' --wait --timeout 3m

for env in dev staging prod; do
  kubectl --context kind-gitops create namespace "$env" --dry-run=client -o yaml |
    kubectl --context kind-gitops apply -f -
done
