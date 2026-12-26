# lib.sh: names and small helpers for the Module 8 lab. deploy.sh, cleanup.sh and validate.sh
# read it, and so do you, in Step 1. Runs in bash and zsh.
# shellcheck shell=bash

export IMAGE=localhost:5005/dojo/my-artifact-app
export KEYS="${KEYS:-$HOME/dojo-labs/artifact-keys}"
REGISTRY=lab-registry
API=http://localhost:5005/v2/dojo/my-artifact-app
MANIFESTS='Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json, application/vnd.docker.distribution.manifest.list.v2+json'

# The digest that a tag points to, asked from the registry. Prints nothing if there's no such tag.
digest() {
  { curl -sfI -H "$MANIFESTS" "$API/manifests/$1" || true; } | tr -d '\r' \
    | awk 'tolower($1) == "docker-content-digest:" {print $2}'
}

# All tags that name a commit, one a line.
commit_tags() { curl -s "$API/tags/list" | jq -r '.tags[]?' | grep -E '^[0-9a-f]{7}$' || true; }

# Cosign signs and checks images. It runs beside the registry, so that both see the same address.
cosign() {
  docker run --rm --network "container:$REGISTRY" --user "$(id -u):$(id -g)" -e HOME=/tmp -e COSIGN_PASSWORD \
    -v "$KEYS:/keys" -w /keys ghcr.io/sigstore/cosign/cosign:v3.1.3 "$@"
}

# Succeeds only if this exact image was signed with your key.
signed() { cosign verify --key cosign.pub --private-infrastructure "$IMAGE@$1" > /dev/null 2>&1; }
