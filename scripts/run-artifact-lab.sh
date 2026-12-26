#!/usr/bin/env bash
# scripts/run-artifact-lab.sh — Yellow Belt 8 from start to finish, as a learner does it: every
# command in its instructions.md, and one right answer for Step 7. Then it checks what the lab
# says to expect. The nightly runs it (live-acceptance.yml). Needs docker, jq, cookiecutter, a
# Git name and email, uFawkesDevX in ~/dojo-labs, and no container called lab-registry.
set -euo pipefail

DOJO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
lab="yellow-belt/module-08-artifact-management/lab-01"
transcript="$(mktemp)"

# What the text asks for between two blocks. The numbers are the order of the bash blocks in
# instructions.md, so update them if a block is added or removed.
export AFTER_BLOCK_12="NEW=\$(git rev-parse --short=7 HEAD)
bash \"\$LAB/deploy.sh\" staging \"\$NEW\" || echo 'the new one is refused too'
cosign sign --yes --key cosign.key --signing-config signing.json \"\$IMAGE@\$(digest \"\$NEW\")\"
bash \"\$LAB/deploy.sh\" staging \"\$NEW\"
bash \"\$LAB/deploy.sh\" production \"\$NEW\"
bash \"\$LAB/cleanup.sh\" 2 --delete
sleep 2
curl -s http://localhost:8092/"

status=0
"$DOJO_DIR/scripts/run-lab-instructions.sh" "$DOJO_DIR/$lab/instructions.md" 2>&1 | tee "$transcript" || status=$?
[ "$status" -eq 0 ] || docker logs --tail 20 lab-registry 2>&1 || true

echo "== what the lab tells the learner to expect"
fail=0
expect() { # <wanted> <got> <what it shows>
  if [ "$1" = "$2" ]; then echo "ok   $3"; else
    printf 'FAIL %s\n  wanted: %s\n  got:    %s\n' "$3" "$1" "$2" >&2
    fail=1
  fi
}
line() { grep -E -- "$1" "$transcript" | sed -n "${2:-1}p"; }
sha() { grep -oE 'sha256:[0-9a-f]{12,64}' <<< "$1" | head -1; }
expect 3 "$(grep -c '^REFUSED' "$transcript")" "an unsigned image is refused, a swapped one, and the next version before it's signed"
expect yes "$([ -n "$(line '^my-artifact-app|^/my-artifact-app-staging')" ] \
  && [ "$(sha "$(line '^/my-artifact-app-staging')")" = "$(sha "$(line '^/my-artifact-app-production')")" ] && echo yes)" \
  "staging and production run the same digest"
before="$(sha "$(line '^before: ')")"
expect yes "$([ -n "$before" ] && [ "$before" != "$(sha "$(line '^now: ')")" ] && echo yes)" "the tag moved to another image"
expect "$before" "$(sha "$(line "^localhost:5005/dojo/my-artifact-app@$before" 1)")" "production still runs the image from before the swap"
expect 3 "$(grep -c '^would delete' "$transcript")" "the clean-up says what it would delete"
expect yes "$(grep -q '^The registry went from' "$transcript" && echo yes)" "the clean-up reports the space"
expect yes "$(grep -q 'version 5, is running' "$transcript" && echo yes)" "the newest version reaches production"
expect "Failed : 0" "$(line '^Failed :')" "the lab's own check passes"
expect 0 "$(docker ps -aq --filter name=my-artifact-app --filter name=lab-registry | wc -l | tr -d ' ')" "nothing is left after the clean up"
[ "$status" -eq 0 ] || fail=1
exit "$fail"
