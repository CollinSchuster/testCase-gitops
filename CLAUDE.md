# testCase-gitops

Portfolio project: a GitOps pipeline on a local Kubernetes cluster, plus chaos experiments. Explain each new tool briefly and add it to `docs/GLOSSARY.md`.

## Rules

- Decisions are in `docs/adr/`. Read them before changing the design.
- Runs locally at no cost, on a 16 GB Intel Mac with Docker limited to 8 GB. Keep everything in the cluster under about 7 GB.
- No secrets in Git or chat. Check for secrets and personal details before every push.
- Nothing may be reachable from outside this Mac: services stay ClusterIP, and access is by port-forward.
- Scripts must be safe to re-run. Always pass `--context kind-gitops`.
- Pin versions. Conventional Commit messages. Never rewrite history.

## Versions

Command line tools: kubectl 1.37.4, kind 0.33.0, Helm 4.3.3, argocd 3.6.7, kargo 1.12.10, Trivy 0.77.0, Cosign 3.1.7, Syft 1.58.0, k6 2.4.0, uv 0.14.0.
Versions of things installed in the cluster are pinned in `scripts/`.

## Phases

| Phase | State |
|---|---|
| 0. Setup | Done |
| 1. App and CI | Done. CI publishes a signed image to GHCR on every push to `main` |
| 2. Cluster, Helm, Argo CD | Done |
| 3. Kargo promotion | Installed and finding images. Waiting for a GitHub token: `scripts/kargo-credentials.sh`. Then promote the newest image and check the smoke tests |
| 4. Kyverno policies | Done. `make policytest` proves them |
| 5. Observability, SLOs, canaries | Done |
| 6. Chaos game days | Done. First run: `docs/gamedays/2026-12-25.md` |
| 7. README, demo, resume bullets | README done. Demo script and bullets to do |
