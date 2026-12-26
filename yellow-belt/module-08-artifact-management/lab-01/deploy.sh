#!/usr/bin/env bash
# deploy.sh: put an image that's already in the registry into an environment. It builds nothing,
# and it refuses an image that wasn't signed with your key.
#
# Usage: deploy.sh <staging|production> <tag>
set -euo pipefail
source "$(dirname "$0")/lib.sh"

environment="${1:?usage: deploy.sh <staging|production> <tag>}"
tag="${2:?usage: deploy.sh <staging|production> <tag>}"
case "$environment" in
  staging) port=8091 ;;
  production) port=8092 ;;
  *)
    echo "There is no environment called $environment"
    exit 1
    ;;
esac

# 1. Ask the registry which image the tag means right now. From here on, only the digest counts.
digest="$(digest "$tag")"
[ -n "$digest" ] || {
  echo "The registry has no image with the tag $tag"
  exit 1
}

# 2. No valid signature, no deploy. What runs now keeps running.
signed "$digest" || {
  echo "REFUSED: $tag is ${digest:0:19}, and it isn't signed with your key"
  exit 1
}

# 3. Run exactly that image.
docker pull -q "$IMAGE@$digest" > /dev/null
docker rm -f "my-artifact-app-$environment" > /dev/null 2>&1 || true
docker run -d --init --name "my-artifact-app-$environment" -p "127.0.0.1:$port:8080" "$IMAGE@$digest" > /dev/null

# 4. Mark it in the registry, so that a clean-up knows what is in use.
type="$(curl -sfI -H "$MANIFESTS" "$API/manifests/$digest" | tr -d '\r' | awk 'tolower($1) == "content-type:" {print $2}')"
curl -sf -H "$MANIFESTS" "$API/manifests/$digest" \
  | curl -sf -X PUT -H "Content-Type: $type" --data-binary @- "$API/manifests/$environment" > /dev/null

echo "$environment runs $tag, which is ${digest:0:19}, at http://localhost:$port"
