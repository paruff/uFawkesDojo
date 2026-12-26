#!/usr/bin/env bash
# scripts/run-gitops-lab.sh — White Belt 3 from start to finish, as a learner does it: every
# command in its instructions.md, the agent in the background instead of a second terminal, and
# the edits the text asks for. Then it checks what the lab says to expect. The nightly runs it
# (live-acceptance.yml). Needs docker, git, curl, a Git name and email, and no ~/dojo-labs/gitops.
set -euo pipefail

DOJO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
lab="white-belt/module-03-gitops-principles/lab-01"
file="$HOME/dojo-labs/gitops/environment/compose.yaml"
transcript="$(mktemp)"
agent_log="$(mktemp)"

# The second terminal's command, read from the lab so that this can't drift from it.
agent="$(grep -m1 '^bash .*reconcile\.sh ' "$DOJO_DIR/$lab/instructions.md")"

# What the text asks for between two blocks. The numbers are the order of the bash blocks in
# instructions.md, so update them if a block is added or removed.
start="(cd '$DOJO_DIR' && exec $agent) >> '$agent_log' 2>&1 &
AGENT=\$!"
stop="kill \$AGENT; wait \$AGENT || true"
export AFTER_BLOCK_1="$start
trap 'kill \$AGENT 2> /dev/null || true' EXIT
for _ in \$(seq 60); do curl -sf http://localhost:8093/ > /dev/null && break; sleep 1; done"
export AFTER_BLOCK_2="sed -i 's/Version one/Version two/' '$file'"
export AFTER_BLOCK_6="$stop"
export AFTER_BLOCK_7="$start"
export AFTER_BLOCK_8="sed -i 's/Version two/Verzion three/' '$file'"
# Step 6, one right answer
export AFTER_BLOCK_10="cat >> '$file' <<'EOY'
  status:
    image: hashicorp/http-echo:1.0.0
    command: [\"-listen=:5678\", \"-text=All good\"]
    ports: [\"127.0.0.1:8094:5678\"]
EOY
git -C environment commit -q -am 'Run a status app too'
git -C environment push -q
sleep 15
curl -s http://localhost:8094/"
export AFTER_BLOCK_11="$stop
bash '$DOJO_DIR/$lab/validate.sh' > /dev/null && echo 'check passed without an agent' || echo 'check fails without an agent'"

echo "== the lab's check before a learner has done anything"
before=0
bash "$DOJO_DIR/$lab/validate.sh" || before=$?

status=0
"$DOJO_DIR/scripts/run-lab-instructions.sh" "$DOJO_DIR/$lab/instructions.md" 2>&1 | tee "$transcript" || status=$?

echo "== the agent's terminal"
cat "$agent_log"

echo "== what the lab tells the learner to expect"
fail=0
expect() { # <wanted> <got> <what it shows>
  if [ "$1" = "$2" ]; then echo "ok   $3"; else
    printf 'FAIL %s\n  wanted: %s\n  got:    %s\n' "$3" "$1" "$2" >&2
    fail=1
  fi
}
# What the app showed, in order. "nothing answers" isn't in it: a quick agent can hide it.
shown=$(grep -E '^(Version|Verzion|Changed|All good)' "$transcript" | paste -sd, -)
expect "Version one,Version one,Version one,Version two,Version two,Changed by hand,Version two,Verzion three,Version two,All good" \
  "$(sed 's/Version two,Version two,Version two,Changed/Version two,Version two,Changed/' <<< "$shown")" "the app shows what the lab says, in order"
expect 2 "$(grep -c "Put it back" "$agent_log" | awk '{print ($1 >= 2) ? 2 : $1}')" "the agent put the app back after the learner removed it, and after the check did"
expect 4 "$(grep -cE '^[0-9a-f]{7,}  .+  [0-9]{4}-[0-9]{2}-[0-9]{2}  ' "$transcript")" "four commits in the history"
expect "Failed      : 0" "$(grep -E '^Failed +:' "$transcript" | head -1)" "the lab's own check passes"
expect 1 "$before" "the check fails before the lab is done"
expect 1 "$(grep -c '^check fails without an agent' "$transcript")" "the check fails when the agent is stopped"
expect 0 "$(docker ps -aq --filter name=dojo-gitops | wc -l | tr -d ' ')" "nothing is left after the clean up"
[ "$status" -eq 0 ] || fail=1
exit "$fail"
