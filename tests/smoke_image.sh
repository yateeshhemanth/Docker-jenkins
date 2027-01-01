#!/usr/bin/env bash
# Builds the Jenkins image, starts it and checks that it comes up.
set -euo pipefail

IMAGE="${IMAGE:-myjenkins-blueocean:2.332.3-1}"
NAME=jenkins-smoke
PORT="${PORT:-8080}"

cleanup() {
  docker logs "$NAME" 2>&1 | tail -40 || true
  docker rm -f "$NAME" >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker build -t "$IMAGE" .
docker rm -f "$NAME" >/dev/null 2>&1 || true
docker run -d --name "$NAME" -p "${PORT}:8080" "$IMAGE" >/dev/null

echo "waiting for Jenkins on port ${PORT}"
code=""
for i in $(seq 1 90); do
  code=$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:${PORT}/login" || true)
  if [[ "$code" == "200" || "$code" == "403" ]]; then
    break
  fi
  if ! docker ps --format '{{.Names}}' | grep -qx "$NAME"; then
    echo "FAIL: container stopped" >&2
    exit 1
  fi
  sleep 2
done

if [[ "$code" != "200" && "$code" != "403" ]]; then
  echo "FAIL: Jenkins didn't answer on /login (last status: ${code:-none})" >&2
  exit 1
fi
echo "Jenkins responded with HTTP $code"

docker exec "$NAME" docker --version
docker exec "$NAME" jenkins-plugin-cli --list 2>/dev/null | grep -E '^(blueocean|docker-workflow) ' || {
  echo "FAIL: blueocean or docker-workflow plugin missing" >&2
  docker exec "$NAME" jenkins-plugin-cli --list || true
  exit 1
}

echo "ok: image builds, Jenkins starts and the plugins are installed"
