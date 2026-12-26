#!/bin/bash
# Validate White Belt Module 03 Lab 01. Needs Docker and Git, and the agent still running.
# It removes the web container once, to see the agent put it back.
# Usage: bash white-belt/module-03-gitops-principles/lab-01/validate.sh   (from the uFawkesDojo root)
# Exit: 0 = all checks passed, 1 = one or more failed.
set -euo pipefail
# shellcheck source=../../devx-lib.sh
source "$(dirname "$0")/../../devx-lib.sh"

REPO="${GITOPS_REPO:-$HOME/dojo-labs/gitops/environment.git}"
PROJECT=dojo-gitops

wanted() { git -C "$REPO" show main:compose.yaml 2> /dev/null; }
from_git() { wanted | docker compose -p "$PROJECT" -f - config "$@" 2> /dev/null; }
# "<service> <hash of its settings>" for each service, in Git and as it runs
hashes_in_git() { from_git --hash '*' | sort; }
hashes_running() {
  docker ps --filter "label=com.docker.compose.project=$PROJECT" \
    --format '{{.Label "com.docker.compose.service"}} {{.Label "com.docker.compose.config-hash"}}' | sort
}
matches_git() { [ -n "$(hashes_in_git)" ] && [ "$(hashes_in_git)" = "$(hashes_running)" ]; }

check_tools() {
  local missing=() cmd
  for cmd in docker git curl; do command -v "$cmd" > /dev/null 2>&1 || missing+=("$cmd"); done
  docker compose version > /dev/null 2>&1 || missing+=("docker compose")
  if [ ${#missing[@]} -eq 0 ]; then
    record_test "Tools" "PASS" "docker, docker compose, git and curl are installed"
  else
    record_test "Tools" "FAIL" "missing: ${missing[*]}"
  fi
}

check_history() {
  local commits
  commits=$(git -C "$REPO" rev-list --count main 2> /dev/null || echo 0)
  if [ "$commits" -ge 5 ] && git -C "$REPO" log main --format=%s | grep -q '^Revert '; then
    record_test "History" "PASS" "$commits commits in the shared repository, with a revert among them"
  else
    record_test "History" "FAIL" "expected 5 or more pushed commits and a revert, found $commits: redo Steps 3 to 6, and push"
  fi
}

check_two_services() {
  local count
  count=$( (from_git --services || true) | wc -l | tr -d ' ')
  if [ "$count" -ge 2 ] && curl -sf --max-time 5 http://localhost:8094/ > /dev/null; then
    record_test "Second app" "PASS" "Git asks for $count apps, and the new one answers on port 8094"
  else
    record_test "Second app" "FAIL" "Git should ask for a second app that answers on port 8094: redo Step 6"
  fi
}

check_matches() {
  if matches_git; then
    record_test "Git matches what runs" "PASS" "every app runs with the settings in Git"
  else
    record_test "Git matches what runs" "FAIL" "what runs differs from Git: is the agent running, and did you push?"
  fi
}

check_agent() {
  docker rm -f "${PROJECT}-web-1" > /dev/null 2>&1 || true
  local waited=0
  while [ "$waited" -lt 30 ]; do
    sleep 2
    waited=$((waited + 2))
    if matches_git && curl -sf --max-time 5 http://localhost:8093/ > /dev/null; then
      record_test "Agent" "PASS" "this check removed the web app, and the agent put it back within ${waited} seconds"
      return
    fi
  done
  record_test "Agent" "FAIL" "this check removed the web app and nothing put it back in 30 seconds: start the agent (Step 2)"
}

log_info "Starting White Belt Module 03 Lab 01 validation..."
check_tools
check_history
check_two_services
check_matches
check_agent

print_summary "White Belt Module 03 Lab 01"
