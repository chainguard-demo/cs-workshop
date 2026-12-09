#!/usr/bin/env bash
# Merge every open Renovate PR on the lab repo, then build and run the result.
# In real life a person reviews each PR and CI runs first. This just closes the loop.
set -euo pipefail
cd "$(dirname "$0")/.."
PORT=${PORT:-3300}
T=$(cat .forgejo-token); A="http://localhost:$PORT/api/v1/repos/lab/renovate-lab"

for n in $(curl -sf -H "Authorization: token $T" "$A/pulls?state=open" \
           | python3 -c 'import json,sys; print(*[p["number"] for p in json.load(sys.stdin)])'); do
  # Forgejo checks mergeability in the background right after a PR opens, so retry.
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    curl -sf -o /dev/null -X POST -H "Authorization: token $T" -H 'Content-Type: application/json' \
      -d '{"Do":"merge"}' "$A/pulls/$n/merge" && { echo "Merged PR $n"; continue 2; }
    sleep 2
  done
  echo "Could not merge PR $n" >&2; exit 1
done

rm -rf .lab-repo && git clone -q "http://localhost:$PORT/lab/renovate-lab.git" .lab-repo
grep '^FROM' .lab-repo/Dockerfile
docker build -q -t renovate-lab:after .lab-repo >/dev/null
docker run --rm --network none renovate-lab:after
rm -rf .lab-repo
