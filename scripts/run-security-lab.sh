#!/usr/bin/env bash
# scripts/run-security-lab.sh — Yellow Belt 7 from start to finish, as a learner does it: every
# command in its instructions.md, and the edits the text asks for. Then it checks what the lab
# says to expect. The nightly runs it (live-acceptance.yml). Needs docker, jq, cookiecutter,
# Python with PyYAML, a Git name and email, and uFawkesDevX in ~/dojo-labs.
set -euo pipefail

DOJO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
lab="yellow-belt/module-07-security-scanning/lab-01"
app="$HOME/dojo-labs/uFawkesDevX/my-secure-app"
work="$(mktemp -d)"

# The contract, read from the lab: the first yaml block, from "stages:" down.
awk '/^```yaml/ && !done {on=1; next} /^```/ && on {on=0; done=1} on' "$DOJO_DIR/$lab/instructions.md" > "$work/stages.yml"
# The lint command with Bandit, the reason for B104 and the /ping page, also from the lab.
bandit="$(grep -m1 'cmd: .*bandit' "$DOJO_DIR/$lab/instructions.md")"
reason="$(grep -m1 '^  # nosec B104' "$DOJO_DIR/$lab/instructions.md")"
awk '/^```python/ {on=1; next} /^```/ {on=0} on' "$DOJO_DIR/$lab/instructions.md" > "$work/ping.py"

cat > "$work/edit.py" << 'PY'
import pathlib
import re
import sys

app, work, step = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]), sys.argv[3]
contract, code = app / ".fawkespipe.yml", app / "src/app.py"
if step == "stages":
    contract.write_text(contract.read_text().split("\nstages:")[0] + "\n" + (work / "stages.yml").read_text())
elif step == "bandit":
    contract.write_text(re.sub(r"        cmd: .*ruff.*", lambda _: sys.argv[4], contract.read_text()))
elif step == "accept":
    code.write_text(code.read_text().rstrip("\n") + sys.argv[4] + "\n")
elif step == "ping":
    text = code.read_text().replace("import os\n", "import os\nimport subprocess\n")
    text = text.replace("import Flask, jsonify", "import Flask, jsonify, request")
    code.write_text(text.replace("if __name__", (work / "ping.py").read_text() + "\n\nif __name__"))
elif step == "fix-ping":
    text = code.read_text().replace('f"ping -c 1 {host}"', '["ping", "-c", "1", "--", host]')
    code.write_text(re.sub(r"shell=True,\s*", "", text))
elif step == "upgrade":
    # Step 3, one right answer: the highest version among the fixes in the report.
    versions = [v.strip() for v in sys.stdin.read().replace(",", "\n").split("\n") if v.strip()]
    best = max(versions, key=lambda v: [int(n) for n in re.findall(r"\d+", v)])
    req = app / "requirements.txt"
    req.write_text(re.sub(r"requests==.*", "requests==" + best, req.read_text()))
PY
edit="python3 '$work/edit.py' '$app' '$work'"

# What the text asks for between two blocks. The numbers are the order of the bash blocks in
# instructions.md, so update them if a block is added or removed.
export AFTER_BLOCK_2="$edit stages"
export AFTER_BLOCK_6="jq -r '.Results[]?.Vulnerabilities[]? | select(.PkgName == \"requests\") | .FixedVersion' artifacts/security/trivy-repo.json | $edit upgrade
grep requests requirements.txt"
export AFTER_BLOCK_11="$edit bandit '$bandit'"
export AFTER_BLOCK_12="$edit accept '$reason'"
export AFTER_BLOCK_13="$edit ping
run && echo 'PIPELINE PASSED' || echo 'PIPELINE STOPPED'
$edit fix-ping
run && echo 'PIPELINE PASSED' || echo 'PIPELINE STOPPED'
git commit -q -am 'Add a page that checks another machine'"

status=0
"$DOJO_DIR/scripts/run-lab-instructions.sh" "$DOJO_DIR/$lab/instructions.md" 2>&1 | tee "$work/transcript" || status=$?

echo "== what the lab tells the learner to expect"
fail=0
expect() { # <wanted> <got> <what it shows>
  if [ "$1" = "$2" ]; then echo "ok   $3"; else
    printf 'FAIL %s\n  wanted: %s\n  got:    %s\n' "$3" "$1" "$2" >&2
    fail=1
  fi
}
runs=$(grep -oE '^PIPELINE (PASSED|STOPPED)' "$work/transcript" | cut -d' ' -f2 | paste -sd, -)
expect "PASSED,STOPPED,PASSED,STOPPED,PASSED,STOPPED,PASSED,STOPPED,PASSED" "$runs" \
  "the pipeline stops for the library, the key, B104 and /ping, and passes after each answer"
has() { grep -qE -- "$1" "$work/transcript" && echo yes || echo no; }
expect yes "$(has '^HIGH[[:space:]]+requests[[:space:]]+CVE-2018-18074')" "the report names the library's hole"
expect yes "$(has 'src/config.py[[:space:]]+1[[:space:]]')" "the report names the file with the key"
expect yes "$(has '^\+AWS_ACCESS_KEY_ID')" "the key is still in the history"
expect yes "$(has 'B104')" "Bandit names B104"
expect yes "$(has 'B602')" "Bandit names the shell call"
expect yes "$(has '^serious holes in the image: [0-9]+$')" "the image scan counts what is in the image"
expect yes "$(has '^Failed : 0$')" "the lab's own check passes"
[ "$status" -eq 0 ] || fail=1
exit "$fail"
