#!/usr/bin/env bash
# Run Renovate once against the lab repo on the local Forgejo.
# Uses the -full image (uv and Python preinstalled) so the uv.lock refresh needs no
# downloads from GitHub, which rate-limits anonymous requests.
set -euo pipefail
cd "$(dirname "$0")/.."
docker run --rm --network renovate-lab \
  -e RENOVATE_PLATFORM=forgejo \
  -e RENOVATE_ENDPOINT=http://renovate-forgejo:3000/api/v1 \
  -e RENOVATE_TOKEN="$(cat .forgejo-token)" \
  -e RENOVATE_REPOSITORIES=lab/renovate-lab \
  -e RENOVATE_GIT_AUTHOR="Renovate Bot <renovate@example.com>" \
  -e LOG_LEVEL="${LOG_LEVEL:-info}" \
  -e RENOVATE_BINARY_SOURCE=global \
  "${RENOVATE_IMAGE:-ghcr.io/renovatebot/renovate:full}"
