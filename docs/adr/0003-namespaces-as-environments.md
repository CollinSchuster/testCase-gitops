# 3. Environments are namespaces in one cluster

**Decision:** dev, staging and prod are namespaces in one kind cluster.

**Why:** three clusters do not fit in 8 GB of memory.

**Cost:** they share a control plane and a node, so this is weaker isolation than a real prod would have.
