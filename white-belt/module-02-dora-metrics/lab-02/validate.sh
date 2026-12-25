#!/usr/bin/env bash
# validate.sh — White Belt Module 02 Lab 02 validation
# Checks: prerequisites, uFawkesObs stack, uFawkesAI scripts, that the event the
# learner emitted in Step 1 reached both dora-api and Loki, Grafana dashboard.
# It emits no deployment itself: that would count in the learner's DORA numbers
# and pass a lab that wasn't done.
# Env overrides: UFAWKESAI_ROOT, GRAFANA_ADMIN_USER, GRAFANA_ADMIN_PASSWORD, DOJO_LAB_REPO.
# Exit: 0 on all pass, 1 on any fail.

set -euo pipefail

CALLER_DIR="$PWD"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
LAB_REPO="${DOJO_LAB_REPO:-your-name/dojo-lab}" # what Step 1 exports as GITHUB_REPOSITORY

# first_with <relative file> <dir>... -> the first dir that holds the file
first_with() {
  local file="$1" dir
  shift
  for dir in "$@"; do
    if [ -f "${dir}/${file}" ]; then
      echo "$dir"
      return 0
    fi
  done
  return 0
}

# The learner runs this from the uFawkesAI checkout, with uFawkesObs next to it.
# uFawkesObs has its own emit-dora-event.sh, so look for the verify script. The
# other places cover running it from uFawkesObs, or with a Dojo checkout alongside.
UFAWKESAI_ROOT="${UFAWKESAI_ROOT:-$(first_with scripts/verify-dora-event-in-loki.sh "$CALLER_DIR" "$CALLER_DIR/../uFawkesAI" "$ROOT/../uFawkesAI")}"
OBS_DIR="$(first_with .env "$CALLER_DIR/../uFawkesObs" "$CALLER_DIR" "$ROOT/../uFawkesObs")"

# Colors
RED='\033[0;31m'
GRN='\033[0;32m'
YLW='\033[1;33m'
NC='\033[0m'

pass=0
fail=0
total=0

log_info() { echo -e "[INFO] $*"; }
log_ok() {
  echo -e "${GRN}[✓]${NC} $*"
  pass=$((pass + 1))
  total=$((total + 1))
}
log_fail() {
  echo -e "${RED}[✗]${NC} $*"
  fail=$((fail + 1))
  total=$((total + 1))
}
log_skip() { echo -e "${YLW}[⊘]${NC} $*"; }

check_cmd() {
  if command -v "$1" > /dev/null 2>&1; then
    log_ok "Prerequisite: $1 is installed"
    return 0
  else
    log_fail "Prerequisite: $1 is NOT installed"
    return 1
  fi
}

check_container() {
  local name="$1"
  # Filter in docker, not grep -q: under pipefail grep exiting early can SIGPIPE docker (AF-24).
  if docker ps --filter "name=^${name}$" --format '{{.Names}}' | grep -q .; then
    log_ok "Stack: $name container is running"
    return 0
  else
    log_fail "Stack: $name container is NOT running"
    return 1
  fi
}

check_url() {
  local url="$1"
  local desc="$2"
  if curl -fsS --max-time 5 "$url" > /dev/null 2>&1; then
    log_ok "$desc: reachable"
    return 0
  else
    log_fail "$desc: NOT reachable"
    return 1
  fi
}

log_info "Starting White Belt Module 02 Lab 02 validation..."

# ── Prerequisites ────────────────────────────────────────────────────────
# Top-level checks are guarded with `|| true` so one failure can't abort the
# run under `set -e` before the remaining checks and the summary report —
# a partial report would hide what actually broke. The exit code still comes
# from the fail counter at the end.
check_cmd docker || true
check_cmd curl || true
check_cmd jq || true
if command -v gh > /dev/null 2>&1; then
  check_cmd gh || true
else
  log_skip "gh (GitHub CLI) not installed; PR metadata will be limited"
fi

# ── uFawkesObs stack ─────────────────────────────────────────────────────
# Container names are uFawkesObs's explicit container_name values; the old
# compose-project-prefixed names (uFawkesObs-dora-api-1, ...) no longer exist.
check_container "ufawkesdora-ingestion" || true

# dora-compute was folded into dora-api (uFawkesObs commit 2c0c84a); its
# in-process loop publishes DORA metrics on /metrics — check that instead.
check_url "http://localhost:8088/metrics" "dora-api DORA metrics (in-process compute)" || true

check_container "grafana" || true

check_url "http://localhost:8088/health" "dora-api Health" || true
check_url "http://localhost:3000/api/health" "Grafana Health" || true

# ── uFawkesAI scripts ────────────────────────────────────────────────────
VERIFY_SCRIPT="${UFAWKESAI_ROOT}/scripts/verify-dora-event-in-loki.sh"
if [ -f "$VERIFY_SCRIPT" ]; then
  log_ok "uFawkesAI scripts: found in ${UFAWKESAI_ROOT}"
else
  log_fail "uFawkesAI scripts: not found. Run this from inside your uFawkesAI checkout, or set UFAWKESAI_ROOT"
fi

# ── The learner's event reached dora-api ─────────────────────────────────
# Lab 01 leaves one successful deployment in 30 days: 7/30 = 0.23 per week. The
# Step 1 event makes it two: 0.47. Above 0.4 means dora-api counted it.
frequency=$({ curl -fsS --max-time 5 http://localhost:8088/metrics || true; } \
  | { grep -F "dora_deployment_frequency_per_week{team_id=\"${LAB_REPO}\"" || true; } | awk '{print $NF}')
if awk -v f="${frequency:-0}" 'BEGIN { exit !(f > 0.4) }'; then
  log_ok "DORA metrics: dora-api counted your deployment (${frequency} per week for ${LAB_REPO})"
else
  log_fail "DORA metrics: ${LAB_REPO} is at ${frequency:-no value} per week, expected about 0.47. Send Lab 01's events, then redo Step 1 with DORA_INGESTION_URL set, and wait 20 seconds"
fi

# ── The learner's event reached Loki ─────────────────────────────────────
# The Step 3 query, over the last 7 days.
query="{service_name=\"${LAB_REPO##*/}\", exporter=\"OTLP\"} | json | line_format \"{{.body}}\" | json | event=\"deploy-marker\""
loki_out=$(curl -fsSG --max-time 10 http://localhost:3100/loki/api/v1/query_range \
  --data-urlencode "query=${query}" --data-urlencode "since=168h" 2>&1) || true
if jq -e '.data.result | length > 0' <<< "$loki_out" > /dev/null 2>&1; then
  log_ok "Loki: your deploy-marker event is in the logs"
else
  log_fail "Loki: no deploy-marker event from ${LAB_REPO##*/}. Redo Step 1 with OTEL_EXPORTER_OTLP_ENDPOINT set"
  echo "$loki_out" | tail -n 5
fi

# ── The path to Loki works now ───────────────────────────────────────────
# The script sends its own marked job-finish event, which is not a deployment.
# Its output is shown on failure, so "the check couldn't run" and "the event
# never arrived" don't look the same.
verify_rc=0
verify_out=$(GITHUB_REPOSITORY="$LAB_REPO" bash "$VERIFY_SCRIPT" 2>&1) || verify_rc=$?
if [ "$verify_rc" -eq 0 ]; then
  log_ok "verify-dora-event-in-loki.sh: marker event found in Loki"
else
  log_fail "verify-dora-event-in-loki.sh: exit ${verify_rc} (2 = Loki not reachable)"
  echo "$verify_out" | tail -n 20
fi

# ── Grafana dashboard check ──────────────────────────────────────────────
log_info "Checking DORA Metrics dashboard via Grafana API..."
# Anonymous access is disabled in uFawkesObs, so authenticate: the environment
# first, then the .env beside the stack. Provisioned DORA dashboards use the
# ufawkesobs-dora-* uids (the bare dora-* uids never existed here).
GRAFANA_USER="${GRAFANA_ADMIN_USER:-admin}"
GRAFANA_PASS="${GRAFANA_ADMIN_PASSWORD:-}"
if [ -z "$GRAFANA_PASS" ] && [ -n "$OBS_DIR" ]; then
  GRAFANA_PASS=$(grep -E '^GRAFANA_ADMIN_PASSWORD=' "${OBS_DIR}/.env" | cut -d= -f2- || true)
fi
GRAFANA_PASS="${GRAFANA_PASS:-admin}"
if curl -fsS -u "${GRAFANA_USER}:${GRAFANA_PASS}" \
  "http://localhost:3000/api/dashboards/uid/ufawkesobs-dora-metrics" > /dev/null 2>&1; then
  log_ok "Grafana Dashboard: DORA Metrics Dashboard reachable via Grafana API"
else
  # Try the Overview dashboard as fallback (same credentials)
  http_code=$(curl -sS -o /dev/null -w "%{http_code}" \
    "http://localhost:3000/api/dashboards/uid/ufawkesobs-dora-overview" \
    -u "${GRAFANA_USER}:${GRAFANA_PASS}" 2> /dev/null || echo "000")
  if [ "$http_code" = "200" ]; then
    log_ok "Grafana Dashboard: DORA Overview Dashboard reachable (fallback)"
  else
    log_fail "Grafana Dashboard: Grafana API returned HTTP ${http_code} at /api/dashboards/uid/ufawkesobs-dora-metrics — set GRAFANA_ADMIN_PASSWORD to the value in your uFawkesObs .env (anonymous access is disabled)"
  fi
fi

# ── Summary ──────────────────────────────────────────────────────────────
echo
echo "=========================================="
echo "Total Tests: ${total}"
echo "Passed: ${pass}"
echo "Failed: ${fail}"
echo "=========================================="

if [ ${fail} -eq 0 ]; then
  echo -e "${GRN}[✓] All tests passed! ✅${NC}"
  echo
  echo "🎉 Congratulations! You've completed White Belt Module 2 Lab 02."
  echo "   You emitted a delivery event the way a pipeline does,"
  echo "   and found it in both the DORA metrics and the logs."
  echo "   Move on to Module 03: GitOps Principles."
  exit 0
else
  echo -e "${RED}[✗] Some tests failed.${NC}"
  exit 1
fi
