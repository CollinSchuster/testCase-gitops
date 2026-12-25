#!/usr/bin/env bash
# Send steady traffic to one environment from inside the cluster. Returns straight away.
# Usage: scripts/load.sh prod 5m 20   (environment, duration, requests per second)
set -euo pipefail
cd "$(dirname "$0")/.."
env=${1:?usage: load.sh ENV [DURATION] [RATE]} duration=${2:-5m} rate=${3:-20}
[[ $env =~ ^(dev|staging|prod)$ ]] || { echo "Unknown environment: $env" >&2; exit 1; }
k() { kubectl --context kind-gitops -n monitoring "$@"; }

k create configmap k6-script --from-file=chaos/load.js --dry-run=client -o yaml | k apply -f - >/dev/null
k delete job "load-$env" --ignore-not-found >/dev/null
k apply -f - >/dev/null <<YAML
apiVersion: batch/v1
kind: Job
metadata: { name: load-$env }
spec:
  backoffLimit: 0
  ttlSecondsAfterFinished: 3600
  template:
    spec:
      restartPolicy: Never
      automountServiceAccountToken: false
      securityContext: { runAsNonRoot: true, runAsUser: 12345, seccompProfile: { type: RuntimeDefault } }
      containers:
        - name: k6
          image: grafana/k6:2.4.0@sha256:d41bb79cd8de5a7ad619b53570e3712633e8bff0937010a5c6c57a4747e7a276
          args: [run, --quiet, --no-usage-report, /scripts/load.js]
          env:
            - { name: TARGET, value: "$env" }
            - { name: DURATION, value: "$duration" }
            - { name: RATE, value: "$rate" }
          resources: { requests: { cpu: 100m, memory: 64Mi }, limits: { memory: 256Mi } }
          securityContext: { allowPrivilegeEscalation: false, capabilities: { drop: [ALL] } }
          volumeMounts: [{ name: scripts, mountPath: /scripts }]
      volumes: [{ name: scripts, configMap: { name: k6-script } }]
YAML
echo "Sending $rate requests a second to $env for $duration"
