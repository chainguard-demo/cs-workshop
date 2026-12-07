#!/usr/bin/env bash
# Remove everything the lab created.
cd "$(dirname "$0")/.."
docker rm -f renovate-forgejo >/dev/null 2>&1
docker network rm renovate-lab >/dev/null 2>&1
rm -f .forgejo-token
docker rmi renovate-lab:before renovate-lab:after >/dev/null 2>&1
echo "Cleaned up."
