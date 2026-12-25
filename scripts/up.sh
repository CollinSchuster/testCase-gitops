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
CHAOS_MESH_CHART=2.8.10
CERT_MANAGER_CHART=v1.22.0
KARGO_CHART=1.12.10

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
helm_install chaos-mesh chaos-mesh https://charts.chaos-mesh.org \
  "$CHAOS_MESH_CHART" chaos/chaos-mesh-values.yaml
helm_install argo-cd argocd https://argoproj.github.io/argo-helm \
  "$ARGOCD_CHART" argocd/values.yaml
helm_install cert-manager cert-manager https://charts.jetstack.io \
  "$CERT_MANAGER_CHART" kargo/cert-manager-values.yaml

# Kargo's admin password: made here once, and kept only in the cluster.
kubectl --context kind-gitops create namespace kargo --dry-run=client -o yaml |
  kubectl --context kind-gitops apply -f -
if ! kubectl --context kind-gitops -n kargo get secret kargo-admin >/dev/null 2>&1; then
  password=$(openssl rand -hex 16)
  kubectl --context kind-gitops -n kargo create secret generic kargo-admin-password \
    --from-file=password=<(printf %s "$password") --dry-run=client -o yaml |
    kubectl --context kind-gitops apply --server-side -f -
  kubectl --context kind-gitops -n kargo create secret generic kargo-admin \
    --from-file=ADMIN_ACCOUNT_PASSWORD_HASH=<(kargo hash-password --password-stdin <<<"$password" | tr -d '\n') \
    --from-file=ADMIN_ACCOUNT_TOKEN_SIGNING_KEY=<(openssl rand -hex 32 | tr -d '\n')
  unset password
fi
helm --kube-context kind-gitops upgrade --install kargo oci://ghcr.io/akuity/kargo-charts/kargo \
  --version "$KARGO_CHART" --namespace kargo --values kargo/values.yaml --wait --timeout 5m

# From here on, Argo CD deploys whatever is on the main branch on GitHub.
kubectl --context kind-gitops apply -f argocd/projects.yaml -f argocd/root.yaml
