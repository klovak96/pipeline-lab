#!/usr/bin/env bash
set -euo pipefail

tag="${1:-}"
if [[ ! "$tag" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Usage: $0 VERSION (e.g. 1.0.0)" >&2
    exit 2
fi

server_id="${JF_SERVER_ID:-pipeline-lab}"
registry=localhost:18081
source_image="$registry/docker/klovak96/pipeline-lab:$tag"
staging_image="$registry/docker-staging-local/pipeline-lab:$tag"

docker pull --platform linux/amd64 "$source_image"
docker tag "$source_image" "$staging_image"
docker push "$staging_image"
jf rt docker-promote pipeline-lab docker-staging-local docker-release-local \
    --server-id="$server_id" --source-tag="$tag" --copy=true
jf rt s "docker-release-local/pipeline-lab/$tag/*" --server-id="$server_id"
