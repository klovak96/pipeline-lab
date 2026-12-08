#!/usr/bin/env bash
set -euo pipefail

server_id="${JF_SERVER_ID:-pipeline-lab}"

create_repo() {
    local key="$1" config="$2"
    jf api "/artifactory/api/repositories/$key" --server-id="$server_id" \
        -X PUT -H 'Content-Type: application/json' -d "$config"
}

create_repo docker-ghcr '{"rclass":"remote","packageType":"docker","url":"https://ghcr.io","dockerApiVersion":"V2"}'
create_repo docker '{"rclass":"virtual","packageType":"docker","repositories":["docker-ghcr"]}'
create_repo docker-staging-local '{"rclass":"local","packageType":"docker","dockerApiVersion":"V2"}'
create_repo docker-release-local '{"rclass":"local","packageType":"docker","dockerApiVersion":"V2"}'
