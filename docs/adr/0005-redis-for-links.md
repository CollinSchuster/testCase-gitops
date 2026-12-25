# 5. Keep links in Redis

**Decision:** each environment has one small Redis with a disk. The app itself stores nothing.

**Why:** with several copies of the app, a link created by one must work on all of them. It also gives the chaos experiments a real dependency to break.

**Cost:** one Redis is a single point of failure. When it is down the app reports not ready, which is a known limitation.
