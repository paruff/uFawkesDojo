#!/usr/bin/env bash
# scripts/run-devx-labs.sh — White Belt 1 and 4 on a running uFawkesDevX stack
# (Module 1, Steps 1-2), then each lab's validate.sh. The nightly runs it
# (live-acceptance.yml). Needs docker, jq, curl, cookiecutter, a Git name and email,
# uFawkesDevX in ~/dojo-labs, and for Module 4 uFawkesObs there too, set up as in
# Module 2. Module 4 also expects this repo at /path/to/uFawkesDojo, its example path.
#
# Module 1 repeats the commands in its instructions.md, so change them together.
# Module 4 runs its instructions.md itself. Browser-only steps and Module 1 Step 6
# (needs the `coder` CLI) are not covered.
set -euo pipefail

UFDEVX_DIR="${UFDEVX_DIR:-$HOME/dojo-labs/uFawkesDevX}"
GATEWAY_URL="${GATEWAY_URL:-http://localhost:8000}"
export UFDEVX_DIR GATEWAY_URL
DOJO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
YQ=(docker run --rm -i mikefarah/yq:4)

post() { curl -sf -X POST "${GATEWAY_URL}/api/score/specs" -H "Content-Type: application/json" -d @-; }
scaffold() { # <Name> <slug>
  (cd "$UFDEVX_DIR" && rm -rf "$2" && cookiecutter templates/python-flask-app --no-input \
    project_name="$1" project_slug="$2" language="python" registry_namespace="dojo")
}

echo "== White Belt 1: scaffold hello-devx and register it"
scaffold "Hello DevX" hello-devx
"${YQ[@]}" -o=json . < "$UFDEVX_DIR/hello-devx/score.yaml" | post > /dev/null

fail=0
bash "$DOJO_DIR/white-belt/module-01-what-is-idp/lab-01/validate.sh" || fail=1

echo "== White Belt 4: every command in the lab, in order; it runs its own validate.sh"
# What the prose asks for between two blocks. The numbers are the order of the bash blocks in
# instructions.md, so update them if a block is added or removed.
app="$UFDEVX_DIR/my-first-app"
rm -rf "$app"
export AFTER_BLOCK_6="sed -i 's/My First App is running/Version two is running/' '$app/src/app.py'"
export AFTER_BLOCK_8="sed -i 's/^app = Flask.*/&\nGREETING = os.environ[\"GREETING\"]/' '$app/src/app.py'
echo 'GREETING=hello' >> '$app/deploy/staging.env'"
# Step 8, one right answer: give production the setting too, then release it.
export AFTER_BLOCK_12="echo 'GREETING=hello' >> '$app/deploy/production.env'
git -C '$app' commit -q -am 'Give production a greeting'
make deploy APP=my-first-app ENV=staging && make deploy APP=my-first-app ENV=production
sleep 20"
transcript="$(mktemp)"
"$DOJO_DIR/scripts/run-lab-instructions.sh" \
  "$DOJO_DIR/white-belt/module-04-first-deployment/lab-01/instructions.md" 2>&1 | tee "$transcript"

echo "== what the lab tells the learner to expect"
expect() { # <text or pattern> <what it shows>
  if grep -qE -- "$1" "$transcript"; then echo "ok   $2"; else
    echo "FAIL $2 (looked for: $1)" >&2
    fail=1
  fi
}
expect '"message":"Version two is running"' "production shows version two"
expect "KeyError: 'GREETING'" "the broken release prints its reason"
expect '^make stopped with exit code' "the broken release fails in production"
expect '^production does not answer' "production is down after it"
expect '^dora_deployment_frequency_per_week\{team_id="local/my-first-app".*\} 0\.7' "0.7 deployments a week"
expect '^dora_cfr_pct\{team_id="local/my-first-app".*\} 0\.25$' "a 25% change failure rate"
expect '^Failed +: 0' "the lab's own check passes"
exit "$fail"
