#!/bin/bash
# Validate White Belt Module 04 Lab 01 (uFawkesDevX v1.5.0, uFawkesObs v1.0.0).
# Usage: bash white-belt/module-04-first-deployment/lab-01/validate.sh   (from the uFawkesDojo root)
# Exit: 0 = all checks passed, 1 = one or more failed.
set -euo pipefail
# shellcheck source=../../devx-lib.sh
source "$(dirname "$0")/../../devx-lib.sh"

APP=my-first-app
APP_DIR="${UFDEVX_DIR}/${APP}"
DORA_API_URL="${DORA_API_URL:-http://localhost:8088}"

check_history() {
  local n
  n=$(git -C "$APP_DIR" rev-list --count HEAD 2> /dev/null || echo 0)
  if [ "$(git -C "$APP_DIR" rev-parse --show-toplevel 2> /dev/null)" = "$(cd "$APP_DIR" 2> /dev/null && pwd -P)" ] && [ "$n" -ge 3 ]; then
    record_test "Releases" "PASS" "${APP} has ${n} commits"
  else
    record_test "Releases" "FAIL" "${APP_DIR} needs its own Git history with three or more commits: see Steps 2, 4 and 5"
  fi
}

# running_commit <environment>: the commit in the running container's image tag, or nothing.
running_commit() {
  local id image
  id=$(docker compose -p "${APP}-$1" ps -q --status running 2> /dev/null | head -1)
  [ -n "$id" ] || return 0
  image=$(docker inspect --format '{{.Config.Image}}' "$id")
  git -C "$APP_DIR" rev-parse --verify --quiet "${image#"${APP}":}^{commit}" || true
}

check_environment() { # <environment> <port> <step>
  local sha
  sha=$(running_commit "$1")
  if [ -z "$sha" ]; then
    record_test "$1" "FAIL" "no commit of ${APP} is running there: see $3"
  elif [ "$(curl -s --max-time 5 "http://localhost:$2/health" 2> /dev/null | jq -r .status 2> /dev/null)" = "ok" ]; then
    record_test "$1" "PASS" "commit ${sha:0:12} is running and healthy"
  else
    record_test "$1" "FAIL" "commit ${sha:0:12} is running, but http://localhost:$2/health is not ok: see $3"
  fi
}

dora() { # <metric>: its value for this app, or nothing
  curl -s --max-time 5 "${DORA_API_URL}/metrics" 2> /dev/null \
    | awk -v m="$1" 'index($0, m "{") == 1 && /team_id="local\/my-first-app"/ {print $NF; exit}'
}

check_metrics() {
  local cfr recovery
  cfr=$(dora dora_cfr_pct)
  recovery=$(dora dora_fdrt_p50_hours)
  if [ -z "$cfr" ]; then
    record_test "Metrics" "FAIL" "dora-api has no deployments for local/${APP}: see 'No lines' in Troubleshooting"
  elif awk -v c="$cfr" 'BEGIN {exit !(c > 0 && c < 1)}' && [ -n "$recovery" ]; then
    record_test "Metrics" "PASS" "dora-api counted a failed release (rate ${cfr}) and your recovery"
  else
    record_test "Metrics" "FAIL" "dora-api needs a failed release and a recovery (rate ${cfr}): do Steps 5 and 6, then wait 20 seconds"
  fi
}

log_info "Starting White Belt Module 04 Lab 01 validation..."
check_prerequisites
check_stack
check_history
check_environment staging 8091 "Step 3"
check_environment production 8092 "Step 6"
check_metrics

print_summary "White Belt Module 04 Lab 01"
