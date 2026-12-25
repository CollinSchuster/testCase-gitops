# testCase-gitops

Everything that says what runs where: the local cluster, the Helm chart, and the settings for dev, staging and prod. The app's code is in `testCase-app`.

## Quickstart

Needs Docker, kind, kubectl and Helm, with `testCase-app` in the folder next to this one.

```
make up                              # create the cluster (about 90 seconds)
make image                           # build the app and load it into the cluster
make deploy ENV=dev                  # also staging, prod
make promote FROM=dev TO=staging     # copy the image tag onward and commit it
make down                            # delete the cluster and its data
```

To open the app in prod at http://localhost:8080/docs:

```
kubectl --context kind-gitops -n prod port-forward svc/shortener 8080:80
```

`make image`, `make deploy` and `make promote` stand in for CI, Argo CD and Kargo until those are connected.

## Layout

| Folder | What goes in it |
|---|---|
| `cluster/` | kind cluster definition |
| `charts/` | Helm chart for the app and its Redis |
| `envs/` | One folder per environment: `values.yaml` for settings, `image.yaml` for the version it runs |
| `argocd/` | Argo CD applications |
| `kargo/` | Warehouse, stages and promotion config |
| `policies/` | Kyverno policies |
| `chaos/` | Chaos Mesh experiments and k6 load tests |
| `scripts/` | Cluster setup and helper scripts, safe to re-run |
| `docs/` | Decision records (`adr/`), game day results and the glossary |
