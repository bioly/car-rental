#!/usr/bin/env bash
# Smoke test: is the running application healthy, and does the main endpoint answer?
# Usage: bash scripts/smoke-test.sh [base-url]      (default http://localhost:8080)
set -euo pipefail

BASE_URL="${1:-http://localhost:8080}"

echo "Waiting for ${BASE_URL}/actuator/health ..."
for i in $(seq 1 30); do
  if curl -sf "${BASE_URL}/actuator/health" | grep -q '"status":"UP"'; then
    echo "Application is UP (after ${i} tries)"
    break
  fi
  if [ "${i}" -eq 30 ]; then
    echo "Application did not become healthy in time"
    exit 1
  fi
  sleep 2
done

echo "Calling the availability endpoint ..."
body="$(curl -sf "${BASE_URL}/api/v1/availability?start=2030-06-10T10:00&days=3")"
echo "${body}"

for type in SEDAN SUV VAN; do
  echo "${body}" | grep -q "${type}" || { echo "Missing car type in the answer: ${type}"; exit 1; }
done

echo "Smoke test passed"