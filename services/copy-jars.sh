#!/usr/bin/env bash
# Copy freshly built jars from the repo into each service's Docker build folder.
# Usage:  ./copy-jars.sh            (after: mvn -DskipTests package in the repo)
#         docker compose up -d --build
set -euo pipefail

REPO="${REPO:-/mnt/c/Users/NAVIN-KHIEV/Microservice/ecommerce-system/ecommerce-system}"
HERE="$(cd "$(dirname "$0")" && pwd)"

declare -A MODULES=(
  [gateway-service]=gateway-service
  [user-service]=user-service/user-main
  [customer-service]=customer-service/customer-service-main
  [order-service]=order-service/order-service-main
  [payment-service]=payment-service/payment-service-main
  [business-service]=business-service/business-service-main
  [notification-service]=notification-service
)

for svc in "${!MODULES[@]}"; do
  jar=$(ls "$REPO/${MODULES[$svc]}"/target/*.jar 2>/dev/null | grep -v -- '-plain.jar' | head -1 || true)
  if [[ -z "$jar" ]]; then
    echo "!! $svc: no jar in ${MODULES[$svc]}/target (run mvn package first)"; continue
  fi
  rm -f "$HERE/$svc"/*.jar
  cp "$jar" "$HERE/$svc/"
  echo "ok $svc <- $(basename "$jar")"
done
