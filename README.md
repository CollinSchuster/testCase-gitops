# testCase-gitops

A complete GitOps delivery pipeline that runs on one laptop at no cost. Code goes in at one end. Out of the other come signed, tested releases that are undone automatically when they misbehave.

This repo says what runs where. The app, a small URL shortener, is in [testCase-app](https://github.com/CollinSchuster/testCase-app).

```mermaid
flowchart LR
  dev([Developer]) -->|push| app[testCase-app]
  app --> ci[GitHub Actions<br/>test, scan, sign]
  ci -->|signed image| ghcr[(GHCR)]
  subgraph cluster [Local Kubernetes cluster]
    kargo[Kargo] 
    argo[Argo CD]
    kyverno{Kyverno<br/>signed?}
    rollouts[Argo Rollouts<br/>canary]
    prom[Prometheus]
    envs[dev, staging, prod]
  end
  ghcr -.->|new image| kargo
  kargo -->|commits the tag| gitops[testCase-gitops]
  gitops -.->|pulls| argo
  argo --> kyverno --> envs
  envs --> prom --> rollouts
  rollouts -->|continue or undo| envs
```

Nothing outside the cluster holds credentials for it. CI only publishes images, and the cluster pulls everything it needs.

## Measured results

From 25 December 2026, on a 6-core Intel laptop with 8 GB for Docker.

| What | Result |
|---|---|
| A change in Git reaches prod | 25 seconds after the push. Argo CD checks every minute, so it can take a little over one |
| A release that fails 20% of requests is caught and undone | 64 seconds after the push, with no one involved. 96 of 7,200 requests failed |
| Losing one app copy under load | 0 of 1,801 requests failed |
| Losing Redis under load | 11 seconds of errors, no links lost |
| Image size | 84 MB, no shell, not root |

Details are in the [game day report](docs/gamedays/2026-12-25.md) and the [postmortem](docs/postmortems/2026-12-25-grafana-memory.md) of a real mistake made on the way.

## How it stays safe

- **Only our own builds run.** Images are signed by the CI workflow's identity, and the cluster refuses any other image that is not pinned.
- **A bad release stops itself.** A new prod version gets part of the traffic and is judged against the [reliability target](docs/SLO.md).
- **Least access everywhere.** Argo CD can only create the kinds of things the chart uses. The app can only reach its own Redis. Chaos experiments can only touch staging.
- **Nothing is exposed.** Every service is internal to the cluster and opened with a port-forward.

The reasons behind the design are in [docs/adr](docs/adr).

## Known limits

- One node and one Redis per environment, so either is a single point of failure.
- The first canary step is about half of the traffic, because prod has few copies.
- Alerts are visible in Prometheus but are not sent to anyone.
- Kargo is installed and finds new images, but promotes only once it has been given a GitHub token.

## Quickstart

Needs Docker, kind, kubectl, Helm and the Kargo CLI.

```
make up                              # create the cluster and its tools (a few minutes)
make status                          # what Argo CD has deployed
make promote FROM=dev TO=staging     # copy the image tag onward, then git push
make load ENV=prod                   # send test traffic, which a prod release needs
make policytest                      # check that unsafe pods are refused
make dashboard                       # reliability dashboard at http://localhost:3000
make gameday                         # break things in staging and record the effect
make down                            # delete the cluster and its data
```

To open the app in prod at http://localhost:8080/docs:

```
kubectl --context kind-gitops -n prod port-forward svc/shortener 8080:80
```

Argo CD deploys whatever is on `main`, checking every minute. To change an environment, change its files in `envs/` and push. A change made directly in the cluster is undone.

To let Kargo promote, run `scripts/kargo-credentials.sh` once. Until then, `make promote` does it by hand.

To sign in to Argo CD, run `make argocd` and use the name `admin`. This copies the password without showing it (macOS):

```
kubectl --context kind-gitops -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d | pbcopy
```

## Layout

| Folder | What goes in it |
|---|---|
| `cluster/` | kind cluster definition |
| `charts/` | Helm chart for the app and its Redis |
| `envs/` | One folder per environment: `values.yaml` for settings, `image.yaml` for the version it runs |
| `argocd/` | Argo CD applications |
| `kargo/` | Kargo settings, and in `config/` its stages and checks |
| `policies/` | Kyverno settings, and in `rules/` what the cluster accepts |
| `monitoring/` | Prometheus, Grafana and Argo Rollouts settings, and the dashboard |
| `chaos/` | Chaos Mesh experiments and k6 load tests |
| `scripts/` | Cluster setup and helper scripts, safe to re-run |
| `docs/` | Decision records (`adr/`), the reliability target (`SLO.md`), postmortems, game day results and the glossary |
