# testCase-gitops

Portfolio project: a GitOps pipeline on a local Kubernetes cluster, plus chaos experiments. Explain each new tool briefly and add it to `docs/GLOSSARY.md`.

## Rules

- Decisions are in `docs/adr/`. Read them before changing the design.
- Runs locally at no cost, on a 16 GB Intel Mac with Docker limited to 8 GB. Keep everything in the cluster under about 7 GB.
- No secrets in Git or chat. Ask before pushing or creating GitHub repos.
- Scripts must be safe to re-run. Always pass `--context kind-gitops`.
- Pin versions. Conventional Commit messages. Never rewrite history.

## Versions

Command line tools: kubectl 1.37.4, kind 0.33.0, Helm 4.3.3, argocd 3.6.7, kargo 1.12.10, Trivy 0.77.0, Cosign 3.1.7, Syft 1.58.0, k6 2.4.0, uv 0.14.0.
Versions of things installed in the cluster are pinned in `scripts/`.

## Phases

| Phase | State |
|---|---|
| 0. Setup | Done, except the GitHub repos, to be created later |
| 1. App and CI | App, image and workflow done. CI has not run: it needs the app repo on GitHub |
| 2. Cluster, Helm, Argo CD | Cluster and chart done, all three environments run. Argo CD is next and needs this repo on GitHub |
| 3. Kargo promotion | Needs both GitHub repos |
| 4. Kyverno policies | Signature check needs signed images on GHCR |
| 5. Observability, SLOs, canaries | |
| 6. Chaos game days | |
| 7. README, demo, resume bullets | |
