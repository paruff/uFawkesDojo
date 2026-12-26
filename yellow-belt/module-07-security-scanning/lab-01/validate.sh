#!/bin/bash
# Validate Yellow Belt Module 07 Lab 01. Needs Docker. Takes a few minutes: it runs the
# learner's pipeline as it is, and once more on a copy with a bad library.
# Usage: bash yellow-belt/module-07-security-scanning/lab-01/validate.sh   (from the uFawkesDojo root)
# Env overrides: PIPE (uFawkesPipe v3.1.1 folder), APP (the learner's app).
# Exit: 0 = all checks passed, 1 = one or more failed.
set -uo pipefail

PIPE="${PIPE:-$HOME/dojo-labs/uFawkesPipe-3.1.1}"
APP="${APP:-$HOME/dojo-labs/uFawkesDevX/my-secure-app}"

passed=0
failed=0
ok() {
  passed=$((passed + 1))
  echo "[✓] $1"
}
no() {
  failed=$((failed + 1))
  echo "[✗] $1"
}

# run_pipeline <app folder> <log file>
run_pipeline() {
  make -s -C "$PIPE" generate-pipeline FILE="$1/.fawkespipe.yml" OUTPUT="$1/.woodpecker.yml" > "$2" 2>&1 \
    && make -s -C "$1" -f "$PIPE/Makefile" ci-exec >> "$2" 2>&1
}

echo "Checking your work on Module 07 Lab 01..."

missing=""
for cmd in docker git make jq python3; do command -v "$cmd" > /dev/null 2>&1 || missing="$missing $cmd"; done
docker info > /dev/null 2>&1 || missing="$missing docker(not-running)"
[ -f "$PIPE/scripts/generate_woodpecker_yml.py" ] || missing="$missing uFawkesPipe(Step-1)"
[ -f "$APP/.fawkespipe.yml" ] || missing="$missing my-secure-app(Step-2)"
if [ -n "$missing" ]; then
  no "Tools and folders: missing$missing"
  echo "Passed : $passed"
  echo "Failed : $failed"
  exit 1
fi
ok "Tools and folders: all there"

commits=$(git -C "$APP" log --all --format=%h -- src/config.py 2> /dev/null | wc -l | tr -d ' ')
if [ "$commits" -ge 2 ] && ! git -C "$APP" cat-file -e HEAD:src/config.py 2> /dev/null; then
  ok "Leaked key: gone from the app, and still in its history, as Step 4 shows"
else
  no "Leaked key: expected a commit that adds src/config.py and one that removes it: redo Step 4"
fi

if grep -Eq '# nosec B104.*[A-Za-z]{3,}.*[A-Za-z]{3,}' "$APP/src/app.py"; then
  ok "Accepted finding: B104 has a reason next to it"
else
  no "Accepted finding: put '# nosec B104 - ' and your reason at the end of the app.run line (Step 5)"
fi

if grep -q '/ping' "$APP/src/app.py" && ! grep -q 'shell=True' "$APP/src/app.py" \
  && [ "$(grep -c '# nosec' "$APP/src/app.py")" -eq 1 ]; then
  ok "Risky code: /ping no longer goes through a shell, and wasn't waved through"
else
  no "Risky code: keep /ping, call the command without shell=True, and without a nosec (Step 6)"
fi

log="$(mktemp)"
echo "    running your pipeline..."
if ! grep -q 'bandit' "$APP/.fawkespipe.yml"; then
  no "Your pipeline: Bandit isn't in the lint command (Step 5)"
elif run_pipeline "$APP" "$log"; then
  ok "Your pipeline: passes, with the library scan and Bandit in it"
else
  no "Your pipeline: it stops. Run it yourself and read the last lines (Steps 3 to 6)"
fi

# The copy stays beside the app, because some Docker setups can only see the home folder.
copy="$APP-check"
docker run --rm -v "$(dirname "$APP"):/labs" busybox:1.36.1 rm -rf "/labs/$(basename "$copy")"
mkdir "$copy"
git -C "$APP" archive HEAD | tar -x -C "$copy"
cp "$APP/.fawkespipe.yml" "$copy/"
{
  grep -v '^requests' "$APP/requirements.txt"
  echo "requests==2.19.0"
} > "$copy/requirements.txt"
echo "    running it again on a copy with a bad library..."
if run_pipeline "$copy" "$log"; then
  no "Your gate: a library with known holes got through: is dependency_scan enabled? (Step 2)"
elif jq -e '[.Results[]?.Vulnerabilities[]?] | length > 0' "$copy/artifacts/security/trivy-repo.json" > /dev/null 2>&1; then
  ok "Your gate: it stops a library with known holes"
else
  no "Your gate: the copy stopped, but not because of the library. The log is in $log"
fi
docker run --rm -v "$(dirname "$APP"):/labs" busybox:1.36.1 rm -rf "/labs/$(basename "$copy")"

echo
echo "Passed : $passed"
echo "Failed : $failed"
[ "$failed" -eq 0 ]
