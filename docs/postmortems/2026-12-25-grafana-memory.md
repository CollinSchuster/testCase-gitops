# Prod refused requests while Grafana was short of memory

**Impact:** during a load test on 25 December 2026, prod refused at least 108 requests within about 4 seconds at 07:40 UTC. Nobody but the load test was using it.

**Cause:** Grafana's memory limit was 384 MiB, just under what it needs. Linux kept dropping Grafana's program files from memory and reading them back from disk: 524 GB of reads in about 11 minutes. That starved everything on the node, so both prod copies failed their health checks at the same time.

**How it was found:** the node's disk reads were far too high. Per-pod counters showed that nearly all of them came from Grafana, which had hit its memory limit 2.6 million times.

**Fix:** the limit is now 768 MiB. Grafana uses about 380 MiB, disk reads stopped, and the same load test had no refused requests.

**What we learned**
- A memory limit that is slightly too low can slow a whole node without the container ever being killed.
- All environments and the monitoring share one node, so one of them can take down the rest. See decision 3.
- Nothing alerts on node health yet.
