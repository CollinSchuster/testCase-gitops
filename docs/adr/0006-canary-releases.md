# 6. Release to prod gradually, judged against the SLO

**Decision:** Argo Rollouts sends about half of prod's traffic to a new version for one minute. Prometheus data for that version alone decides whether it continues. With no traffic, it pauses.

**Why:** a health check only shows that the app is running. This shows that it works for users.

**Cost:** half is a large share. Without a service mesh the split follows the number of copies, and prod has two. More copies or a mesh would allow a smaller first step.
