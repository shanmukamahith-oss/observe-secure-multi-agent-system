#!/usr/bin/env bash
set -euo pipefail
: "${PROJECT_ID:?}" "${LOCATION:?}"
[[ $(gcloud config get-value project 2>/dev/null) == "$PROJECT_ID" ]] || exit 1
args=(--location="$LOCATION" --project="$PROJECT_ID")
gcloud alpha agent-registry services create github-mcp "${args[@]}" --display-name=github-mcp \
  --mcp-server-spec-type=no-spec --interfaces='url=https://api.githubcopilot.com/mcp/,protocolBinding=JSONRPC'
gcloud alpha agent-registry mcp-servers list "${args[@]}" --format='value(displayName)' | grep -i github
