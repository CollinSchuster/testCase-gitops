# Reliability target (SLO)

Over 30 days, for requests that create or follow a link:

- **99.5% succeed.** A 5xx response is a failure. A 404 for an unknown link is not.
- **95% finish within 300 ms.**

The 0.5% that may fail is the **error budget**. While some is left, releasing is fine. When it runs out, fix reliability first.

## Where it is used

| Place | What it does |
|---|---|
| `monitoring/prometheus.yaml` | Records the error rate and response time, and defines the alerts |
| `monitoring/dashboards/slo.json` | Grafana dashboard: success rate, budget left, and old and new versions side by side |
| `charts/shortener/templates/analysis.yaml` | Judges a new version in prod before it takes all the traffic |

Alerts show in Prometheus and are not sent anywhere yet. Prometheus keeps 3 days of data, so the 30-day figure is not measured locally.

## Undoing a release

A release that misses the target is undone automatically: prod keeps running the old version. Git still names the bad version, so finish the rollback there:

```
git revert <the promotion commit>
make deploy ENV=prod
```

If nobody is using prod during a release, there is nothing to judge, so the release pauses instead of passing. Run `make load ENV=prod` first.
