#!/usr/bin/env bash
# Create the local cluster and the add-ons every environment needs. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")/.."

METRICS_SERVER_CHART=3.14.0
PROMETHEUS_CHART=31.3.1
GRAFANA_CHART=15.5.4
ROLLOUTS_CHART=2.44.2
ARGOCD_CHART=10.20.14
KYVERNO_CHART=3.10.0

if ! kind get clusters 2>/dev/null | grep -qx gitops; then
  kind create cluster --config cluster/kind.yaml --wait 120s
fi

# Reports CPU and memory use, which autoscaling needs.
# kind's node certificates are self-signed, hence --kubelet-insecure-tls.
helm --kube-context kind-gitops upgrade --install metrics-server metrics-server \
  --repo https://kubernetes-sigs.github.io/metrics-server/ --version "$METRICS_SERVER_CHART" \
  --namespace kube-system --set 'args={--kubelet-insecure-tls}' --wait --timeout 3m

helm_install() { # name, namespace, repo, version, values file
  helm --kube-context kind-gitops upgrade --install "$1" "$1" --repo "$3" --version "$4" \
    --namespace "$2" --create-namespace --values "$5" --wait --timeout 3m
}

for env in dev staging prod monitoring; do
  kubectl --context kind-gitops create namespace "$env" --dry-run=client -o yaml |
    kubectl --context kind-gitops apply -f -
done
kubectl --context kind-gitops -n monitoring create configmap grafana-dashboards \
  --from-file=monitoring/dashboards --dry-run=client -o yaml |
  kubectl --context kind-gitops apply -f -

helm_install prometheus monitoring https://prometheus-community.github.io/helm-charts \
  "$PROMETHEUS_CHART" monitoring/prometheus.yaml
helm_install grafana monitoring https://grafana-community.github.io/helm-charts \
  "$GRAFANA_CHART" monitoring/grafana.yaml
helm_install argo-rollouts argo-rollouts https://argoproj.github.io/argo-helm \
  "$ROLLOUTS_CHART" monitoring/rollouts.yaml
helm_install kyverno kyverno https://kyverno.github.io/kyverno \
  "$KYVERNO_CHART" policies/kyverno-values.yaml
helm_install argo-cd argocd https://argoproj.github.io/argo-helm \
  "$ARGOCD_CHART" argocd/values.yaml

# From here on, Argo CD deploys whatever is on the main branch on GitHub.
kubectl --context kind-gitops apply -f argocd/projects.yaml -f argocd/root.yaml
