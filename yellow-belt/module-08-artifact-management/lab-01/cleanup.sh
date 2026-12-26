#!/usr/bin/env bash
# cleanup.sh: remove old images from the lab's registry. It keeps the newest ones, and whatever
# staging and production use, however old. Without --delete it only says what it would do.
#
# Usage: cleanup.sh <how many to keep> [--delete]
set -euo pipefail
source "$(dirname "$0")/lib.sh"

keep="${1:?usage: cleanup.sh <how many to keep> [--delete]}"
really="${2:-}"

built() { # when the image behind a tag was built
  local config
  config="$(curl -sf -H "$MANIFESTS" "$API/manifests/$1" | jq -r '.config.digest')"
  curl -sfL "$API/blobs/$config" | jq -r .created
}
size() { docker exec "$REGISTRY" du -sk /var/lib/registry | awk '{printf "%.1f MB", $1 / 1024}'; }

staging="$(digest staging)"
production="$(digest production)"
number=0
for tag in $(for t in $(commit_tags); do echo "$(built "$t") $t"; done | sort -r | awk '{print $2}'); do
  number=$((number + 1))
  digest="$(digest "$tag")"
  if [ "$digest" = "$production" ]; then
    echo "keep    $tag  production runs it"
  elif [ "$digest" = "$staging" ]; then
    echo "keep    $tag  staging runs it"
  elif [ "$number" -le "$keep" ]; then
    echo "keep    $tag  one of the newest $keep"
  elif [ "$really" = "--delete" ]; then
    echo "delete  $tag"
    curl -s -o /dev/null -X DELETE "$API/manifests/$tag"
    # Its signature goes too.
    curl -s -o /dev/null -X DELETE "$API/manifests/${digest/:/-}"
  else
    echo "would delete  $tag"
  fi
done

if [ "$really" = "--delete" ]; then
  before="$(size)"
  # Removing a tag frees no space. This removes what no tag points to any more.
  docker exec "$REGISTRY" registry garbage-collect --delete-untagged /etc/distribution/config.yml > /dev/null 2>&1
  docker restart "$REGISTRY" > /dev/null
  echo "The registry went from $before to $(size)"
fi
