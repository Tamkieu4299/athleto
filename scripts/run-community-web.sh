#!/usr/bin/env bash
# Tennis community dev: backend container (light stack) + Vite on the host.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA="$ROOT/infra"
WEBAPP="$ROOT/webapp"
API_HOST="${API_HOST:-127.0.0.1}"
API_PORT="${API_PORT:-8000}"
WEB_HOST="${WEB_HOST:-127.0.0.1}"
WEB_PORT="${WEB_PORT:-5174}"
DOCKER_STARTED=0

log() { printf '\n▸ %s\n' "$*"; }

compose() {
  (cd "$INFRA" && docker compose "$@")
}

require_docker() {
  command -v docker >/dev/null || {
    echo "Docker is required. Install Docker Desktop or the Docker CLI." >&2
    exit 1
  }
  docker info >/dev/null 2>&1 || {
    echo "Docker daemon is not running. Start Docker and try again." >&2
    exit 1
  }
}

setup_webapp() {
  log "Webapp: npm dependencies"
  if [[ ! -d "$WEBAPP/node_modules" ]]; then
    (cd "$WEBAPP" && npm install)
  fi
}

start_backend_docker() {
  log "Backend: docker compose up (API only, LIGHT_STACK)"
  compose up -d --build backend
  DOCKER_STARTED=1
}

wait_for_url() {
  local url=$1
  local attempts=${2:-60}
  local i
  for i in $(seq 1 "$attempts"); do
    if curl -fsS -o /dev/null --max-time 2 "$url" 2>/dev/null; then
      return 0
    fi
    sleep 1
  done
  return 1
}

cleanup() {
  log "Stopping dev servers…"
  [[ -n "${VITE_PID:-}" ]] && kill "$VITE_PID" 2>/dev/null || true
  if [[ "$DOCKER_STARTED" -eq 1 ]] && [[ "${KEEP_DOCKER:-0}" != 1 ]]; then
    log "Stopping Docker backend (set KEEP_DOCKER=1 to leave it running)"
    compose stop backend 2>/dev/null || compose down
  fi
  wait 2>/dev/null || true
}

trap cleanup EXIT INT TERM

require_docker
setup_webapp
start_backend_docker

log "Starting community web on http://${WEB_HOST}:${WEB_PORT}"
(
  cd "$WEBAPP"
  exec npm run dev -- --host "$WEB_HOST" --port "$WEB_PORT"
) &
VITE_PID=$!

log "Waiting for API at http://${API_HOST}:${API_PORT}/health"
if wait_for_url "http://${API_HOST}:${API_PORT}/health" 60; then
  log "API ready"
else
  echo "API did not become healthy in time. Recent backend logs:" >&2
  compose logs --tail=40 backend >&2 || true
  exit 1
fi

if wait_for_url "http://${WEB_HOST}:${WEB_PORT}/" 30; then
  log "Webapp ready — open http://${WEB_HOST}:${WEB_PORT}/"
  log "Organizer demo: sarah.chen@gmail.com / password123"
else
  echo "Webapp did not start in time." >&2
  exit 1
fi

printf '\nPress Ctrl+C to stop the webapp and backend container.\n\n'
wait "$VITE_PID"