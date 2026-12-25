# Glossary

| Term | Meaning |
|---|---|
| Image | A packaged app with everything it needs to run, like a virtual environment that includes the operating system files |
| Container | A running copy of an image |
| Distroless | An image with no shell or package manager, only what the app needs |
| SBOM | Software bill of materials: a list of everything inside an image |
| Cluster | The machines Kubernetes manages. Here it is one node, running inside Docker |
| kind | "Kubernetes in Docker": the tool that creates the local cluster |
| Pod | The smallest thing Kubernetes runs: one or more containers that live together |
| Deployment | Keeps a chosen number of identical pods running and replaces them during updates |
| StatefulSet | Like a Deployment, for pods that keep data and a fixed name, such as Redis |
| Service | A stable address that spreads traffic over the ready pods |
| Namespace | A named section of the cluster. Here, one per environment |
| Liveness probe | A check that restarts a container when it fails |
| Readiness probe | A check that stops traffic to a pod while it fails, without restarting it |
| Requests and limits | The CPU and memory a pod is guaranteed, and the most it may use |
| HPA | Horizontal Pod Autoscaler: adds or removes pods as load changes |
| Helm chart | A template for Kubernetes files, filled in with different values per environment, like Jinja for YAML |
| Promotion | Moving a version that worked in one environment to the next |
| Prometheus | Collects numbers from the app every few seconds and stores them over time |
| Grafana | Draws dashboards from Prometheus data |
| SLO | Service level objective: how reliable the app aims to be, as a number |
| Error budget | The failures the SLO allows. At 99.5%, 5 in every 1,000 requests |
| p95 latency | The time that 95% of requests finish within. An average would hide the slow ones |
| Canary release | Giving a new version part of the traffic first, to limit the damage if it is bad |
| Argo Rollouts | Runs canary releases and undoes them when the numbers are bad |
| k6 | Sends test traffic |
| GitOps | Git holds the wanted state, and a tool in the cluster keeps making the cluster match it |
| Argo CD | That tool. It pulls from Git, so nothing outside the cluster needs access to it |
| Sync and drift | Drift is when the cluster differs from Git. A sync removes the difference |
| App of apps | One Argo CD application that creates the others, so only one is added by hand |
| Network policy | A firewall rule between pods: who may talk to whom |
| Kyverno | Checks every new pod against our rules, and refuses the ones that break them |
| Admission control | The step where Kubernetes can refuse something before it is created |
| Cosign keyless signing | Signing an image with the build's own GitHub identity, so there is no key to steal |
| Supply chain security | Proving that what runs is what we built, from code to cluster |
| Kargo | Moves a version from one environment to the next by committing to Git |
| Warehouse, freight, stage | Kargo's words: what it watches, a version it found, and an environment |
| Smoke test | A short check that the basics work |
| Chaos engineering | Breaking things on purpose, to learn how the system copes before it happens for real |
| Game day | A planned session of doing that |
| Blameless postmortem | A write-up of what went wrong that looks for causes, not for someone to blame |
| Single point of failure | A part with no backup |
