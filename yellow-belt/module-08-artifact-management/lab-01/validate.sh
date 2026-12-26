#!/bin/bash
# Validate Yellow Belt Module 08 Lab 01. Needs Docker and the lab's registry still running.
# It pushes one small unsigned image, to see that deploy.sh refuses it, and removes it again.
# Usage: bash yellow-belt/module-08-artifact-management/lab-01/validate.sh   (from the uFawkesDojo root)
# Exit: 0 = all checks passed, 1 = one or more failed.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$here/lib.sh"
APP="${APP:-$HOME/dojo-labs/uFawkesDevX/my-artifact-app}"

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
finish() {
  echo
  echo "Passed : $passed"
  echo "Failed : $failed"
  [ "$failed" -eq 0 ]
  exit
}
runs() { docker inspect -f '{{.Config.Image}}' "my-artifact-app-$1" 2> /dev/null | sed 's/.*@//'; }

echo "Checking your work on Module 08 Lab 01..."

if ! curl -sf http://localhost:5005/v2/ > /dev/null || [ ! -f "$KEYS/cosign.pub" ]; then
  no "Registry and key: the registry doesn't answer, or your key pair is missing (Step 1)"
  finish
fi
ok "Registry and key: both there"

production="$(runs production)"
if [ -n "$production" ] && [ "$production" = "$(runs staging)" ]; then
  ok "One image: staging and production run ${production:0:19}"
else
  no "One image: staging and production should run the same digest (Steps 4 and 7)"
fi

newest="$(git -C "$APP" rev-parse --short=7 HEAD 2> /dev/null)"
if [ -n "$newest" ] && [ -n "$production" ] && [ "$(digest "$newest")" = "$production" ]; then
  ok "Traceable: production runs your newest commit, $newest"
else
  no "Traceable: production should run the image tagged with your newest commit (Step 7)"
fi

if [ -n "$production" ] && signed "$production"; then
  ok "Signed: production's image carries your signature"
else
  no "Signed: production's image has no valid signature from your key (Steps 3 and 7)"
fi

printf 'FROM scratch\nLABEL unsigned=yes\n' | docker build -q -t "$IMAGE:check-unsigned" - > /dev/null 2>&1
docker push -q "$IMAGE:check-unsigned" > /dev/null 2>&1
said="$(bash "$here/deploy.sh" staging check-unsigned 2>&1)"
if grep -q '^REFUSED' <<< "$said" && [ "$(runs staging)" = "$production" ]; then
  ok "Unsigned images: deploy.sh refused one, and staging didn't change"
else
  no "Unsigned images: deploy.sh should have refused one. It said: $said"
fi
curl -s -o /dev/null -X DELETE "$API/manifests/check-unsigned"
docker image rm -f "$IMAGE:check-unsigned" > /dev/null 2>&1

count="$(commit_tags | wc -l | tr -d ' ')"
if [ "$count" -ge 1 ] && [ "$count" -le 3 ] && [ "$(digest production)" = "$production" ]; then
  ok "Clean-up: $count commit tags left, and production's image is still there"
else
  no "Clean-up: $count commit tags left, expected 3 at most, and production's image marked (Steps 6 and 7)"
fi

finish
