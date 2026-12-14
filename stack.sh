#!/usr/bin/env bash
# Manage all docker compose stacks in this repo.
# Usage:
#   ./stack.sh up            # start infra + services (in order)
#   ./stack.sh up --build    # same, but rebuild service images (run services/copy-jars.sh first)
#   ./stack.sh infra         # start infra only (no microservices)
#   ./stack.sh down          # stop everything (reverse order, volumes kept)
#   ./stack.sh ps            # show status of every stack
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
NETWORK=ecommerce-net

# Start order matters: DB/config/registry first, app services last.
INFRA=(. redis nacos keycloak kafka rocketMQ seata)
APPS=(services)

compose() { # $1 = dir, rest = compose args
  local dir="$1"; shift
  echo ">> [$dir] docker compose $*"
  (cd "$ROOT/$dir" && docker compose "$@")
}

ensure_network() {
  docker network inspect "$NETWORK" >/dev/null 2>&1 || docker network create "$NETWORK"
}

cmd="${1:-up}"; shift || true
case "$cmd" in
  up)
    ensure_network
    for d in "${INFRA[@]}"; do compose "$d" up -d; done
    for d in "${APPS[@]}";  do compose "$d" up -d "$@"; done
    ;;
  infra)
    ensure_network
    for d in "${INFRA[@]}"; do compose "$d" up -d; done
    ;;
  down)
    all=("${INFRA[@]}" "${APPS[@]}")
    for ((i=${#all[@]}-1; i>=0; i--)); do compose "${all[i]}" down; done
    ;;
  ps)
    for d in "${INFRA[@]}" "${APPS[@]}"; do compose "$d" ps; done
    ;;
  *)
    echo "usage: $0 {up [--build]|infra|down|ps}"; exit 1 ;;
esac
