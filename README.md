# testCase-gitops

Everything that says what runs where: the local cluster, the Helm chart, and the settings for dev, staging and prod. The app's code is in `testCase-app`.

## Quickstart

Needs Docker, kind, kubectl and Helm.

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

`make promote` stands in for Kargo until that is connected.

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
