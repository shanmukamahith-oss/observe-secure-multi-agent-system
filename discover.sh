#!/usr/bin/env bash
set -euo pipefail
: "${PROJECT_ID:?}" "${LOCATION:?}" "${API_ROOT:?}"
gcloud alpha agent-registry agents list --location="$LOCATION" --project="$PROJECT_ID" --format='table(displayName)'
curl -fsS -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "X-Goog-User-Project: $PROJECT_ID" "https://apphub.googleapis.com/v1/$API_ROOT/discoveredWorkloads" |
  jq -r '.discoveredWorkloads[]? | [.workloadProperties.functionalType.type // "-",.workloadReference.uri] | @tsv'
