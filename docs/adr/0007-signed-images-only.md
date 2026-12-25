# 7. Run only images signed by our own CI

**Decision:** Kyverno refuses any pod in dev, staging or prod whose app image was not signed by the `testCase-app` workflow on `main`. Other images must be pinned by digest. If the check itself cannot run, the pod is refused.

**Why:** someone who can push an image, but cannot get code through CI on `main`, cannot run anything in the cluster.

**Cost:** starting a pod needs Kyverno to be up and GHCR to be reachable. Pods that are already running are not affected.
