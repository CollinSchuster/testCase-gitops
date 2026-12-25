# 2. CI never deploys

**Decision:** CI publishes a signed image and stops. Kargo writes image tags to this repo, and Argo CD, inside the cluster, pulls them. Until Kargo is installed, `make promote` does Kargo's part by hand.

**Why:** CI holds no cluster credentials, so a compromised build cannot change prod directly.

**Cost:** more moving parts than a `kubectl apply` at the end of CI.
