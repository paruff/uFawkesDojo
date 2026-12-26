#!/usr/bin/env bash
# reconcile.sh: a small GitOps agent for the Module 3 lab. Stop it with Ctrl+C.
#
# Again and again it reads what Git says should run, and makes it so. It is short so that you
# can read it. It is for learning, not for real systems: Green Belt uses Argo CD.
#
# Usage: reconcile.sh <Git repository>      EVERY=<seconds between looks, default 5>
set -uo pipefail

repo="${1:?usage: reconcile.sh <Git repository>}"
project=dojo-gitops
copy="$(mktemp -d)"
trap 'rm -rf "$copy"' EXIT
trap 'echo; exit 0' INT TERM

say() { echo "$(date +%H:%M:%S)  $*"; }
running() { docker ps --no-trunc --quiet --filter "label=com.docker.compose.project=$project" | sort; }

git clone --quiet --branch main "$repo" "$copy/git" || exit 1
say "Watching $repo"

applied=""
while true; do
  # 1. Pull: the agent asks Git. Nothing tells the agent what to do.
  git -C "$copy/git" fetch --quiet origin main && git -C "$copy/git" reset --quiet --hard origin/main \
    || say "Can't read Git. Leaving things as they are."
  commit="$(git -C "$copy/git" log -1 --format='%h (%s)')"

  # 2. Compare and apply: Compose changes only what differs from the file.
  before="$(running)"
  if docker compose -p "$project" -f "$copy/git/compose.yaml" up -d --remove-orphans > "$copy/log" 2>&1; then
    if [ "$commit" != "$applied" ]; then
      say "Git is at $commit. Applied it."
    elif [ "$before" != "$(running)" ]; then
      say "What was running didn't match Git at $commit. Put it back."
    fi
    applied="$commit"
  else
    say "Couldn't apply $commit: $(tail -n 1 "$copy/log")"
  fi

  # 3. Again, for as long as the agent runs.
  sleep "${EVERY:-5}"
done
