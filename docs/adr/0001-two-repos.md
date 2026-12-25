# 1. Separate app and deployment repos

**Decision:** `testCase-app` holds code and CI. `testCase-gitops` holds everything that says what runs where.

**Why:** a release or rollback is one small commit that does not touch code, the gitops history is a log of every deployment, and access to prod can be limited separately.

**Cost:** a change that needs both code and settings takes two commits.
