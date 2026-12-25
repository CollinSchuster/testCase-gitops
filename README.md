# testCase-gitops

| Folder | What goes in it |
|---|---|
| `charts/` | Helm chart for the app |
| `envs/` | Values for `dev`, `staging` and `prod` |
| `argocd/` | Argo CD applications |
| `kargo/` | Warehouse, stages and promotion config |
| `policies/` | Kyverno policies |
| `chaos/` | Chaos Mesh experiments and k6 load tests |
| `scripts/` | Cluster setup and helper scripts, safe to re-run |
| `docs/adr/` | Architecture decision records, one per file, such as `0001-two-repos.md` |
| `docs/gamedays/` | Game day results and postmortems |
| `docs/GLOSSARY.md` | Terms, added as each tool is introduced |
