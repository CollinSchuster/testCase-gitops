# 4. Minimal images, identified by commit

**Decision:** images are distroless, run as a non-root user, are built for amd64 and arm64, and are tagged with the Git commit SHA. `latest` is never used.

**Why:** fewer packages mean fewer vulnerabilities, and a SHA tag shows exactly which code is running.

**Cost:** there is no shell in the container, so debugging needs `kubectl debug`.
