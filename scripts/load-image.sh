#!/usr/bin/env bash
# Stand-in for CI until the image is on GHCR: build the app at its current commit
# and copy it into the cluster under the name it will have on GHCR.
set -euo pipefail
cd "$(dirname "$0")/../../testCase-app"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "testCase-app has uncommitted changes, so a commit SHA would not describe this image." >&2
  exit 1
fi
image="ghcr.io/collinschuster/testcase-app:$(git rev-parse HEAD)"
docker build --quiet --tag "$image" .
kind load docker-image "$image" --name gitops
echo "Loaded $image"
