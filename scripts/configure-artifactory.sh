#!/usr/bin/env bash
set -euo pipefail

server_id="${JF_SERVER_ID:-pipeline-lab}"

jf api /artifactory/api/system/configuration/baseUrl --server-id="$server_id" \
    -X PUT -H 'Content-Type: text/plain' -d 'http://localhost:18081'

jf api /artifactory/api/system/configuration --server-id="$server_id" \
    -X PATCH -H 'Content-Type: application/yaml' --input=- <<'YAML'
remoteRepositories:
  docker-ghcr:
    type: docker
    url: https://ghcr.io
    enableTokenAuthentication: true
    repoLayout: simple-default
localRepositories:
  docker-staging-local:
    type: docker
    repoLayout: simple-default
  docker-release-local:
    type: docker
    repoLayout: simple-default
virtualRepositories:
  docker:
    type: docker
    repositories:
      - docker-ghcr
YAML
