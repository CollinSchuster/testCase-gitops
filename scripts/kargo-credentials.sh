#!/usr/bin/env bash
# Give Kargo permission to commit to this repo. Asks for a GitHub token without showing it,
# and stores it only in the local cluster. Run it again to replace the token.
#
# Make the token at https://github.com/settings/personal-access-tokens/new
#   Repository access:  only testCase-gitops
#   Permissions:        Contents, read and write. Nothing else.
#   Expiration:         90 days or less
set -euo pipefail
repo=CollinSchuster/testCase-gitops
k() { kubectl --context kind-gitops -n shortener "$@"; }

read -rsp "GitHub token (nothing will show as you paste): " token
echo
[[ $token == github_pat_* ]] || { echo "That is not a fine-grained token, which starts with github_pat_" >&2; exit 1; }

# The token goes in through files and pipes, so it never appears in the process list.
config=$(printf 'header = "Authorization: Bearer %s"\n' "$token")
code=$(curl -s -o /dev/null -w '%{http_code}' --config - "https://api.github.com/repos/$repo" <<<"$config")
[[ $code == 200 ]] || { echo "GitHub did not accept that token (HTTP $code)" >&2; exit 1; }

k create secret generic github \
  --from-literal=repoURL="https://github.com/$repo.git" \
  --from-literal=username="${repo%%/*}" \
  --from-file=password=<(printf %s "$token") --dry-run=client -o yaml |
  k label --local -f - kargo.akuity.io/cred-type=git -o yaml |
  k apply --server-side -f - >/dev/null
echo "Saved in the cluster. Kargo can now promote."
