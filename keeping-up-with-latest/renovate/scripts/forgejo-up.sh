#!/usr/bin/env bash
# Start a throwaway Forgejo (a self-hosted Git forge) and push the lab app to it,
# so Renovate has somewhere to open real pull requests. Nothing leaves your laptop.
set -euo pipefail
cd "$(dirname "$0")/.."

NET=renovate-lab
FORGEJO_IMAGE=codeberg.org/forgejo/forgejo:11
USER=lab PASS=renovate-lab-pw
PORT=${PORT:-3300}  # host port for the Forgejo web UI

docker network inspect "$NET" >/dev/null 2>&1 || docker network create "$NET" >/dev/null
docker rm -f renovate-forgejo >/dev/null 2>&1 || true
docker run -d --name renovate-forgejo --network "$NET" -p "$PORT:3000" \
  -e FORGEJO__security__INSTALL_LOCK=true \
  -e FORGEJO__server__ROOT_URL=http://renovate-forgejo:3000/ \
  -e FORGEJO__database__DB_TYPE=sqlite3 \
  "$FORGEJO_IMAGE" >/dev/null

echo -n "Waiting for Forgejo"
until curl -sf http://localhost:$PORT/api/healthz >/dev/null; do echo -n .; sleep 2; done; echo

docker exec -u git renovate-forgejo forgejo admin user create \
  --username "$USER" --password "$PASS" --email lab@example.com --admin --must-change-password=false >/dev/null

TOKEN=$(curl -sf -u "$USER:$PASS" -H 'Content-Type: application/json' \
  -d '{"name":"renovate","scopes":["write:repository","write:issue","write:user","read:organization"]}' \
  http://localhost:$PORT/api/v1/users/$USER/tokens | sed -E 's/.*"sha1":"([^"]+)".*/\1/')
echo "$TOKEN" > .forgejo-token

curl -sf -u "$USER:$PASS" -H 'Content-Type: application/json' \
  -d '{"name":"renovate-lab","default_branch":"main"}' http://localhost:$PORT/api/v1/user/repos >/dev/null

rm -rf .lab-repo && cp -R app .lab-repo && cd .lab-repo
git init -q -b main && git add -A && git -c user.name=lab -c user.email=lab@example.com commit -qm "Lab app"
git push -q "http://$USER:$PASS@localhost:$PORT/$USER/renovate-lab.git" main
cd .. && rm -rf .lab-repo
echo "Ready: http://localhost:$PORT/$USER/renovate-lab (log in as $USER / $PASS)"
