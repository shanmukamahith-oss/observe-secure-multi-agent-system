#!/usr/bin/env bash
# Read only span names from the last hour. Batch aggregation can lag live discovery.
set -euo pipefail
: "${PROJECT_ID:?}" "${LOCATION:?}"
start=$(python3 -c 'from datetime import datetime,timezone,timedelta;print((datetime.now(timezone.utc)-timedelta(hours=1)).isoformat())')
curl -fsSG -H "X-Goog-User-Project: $PROJECT_ID" -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  "https://cloudtrace.googleapis.com/v1/projects/$PROJECT_ID/traces" \
  --data-urlencode "startTime=$start" --data-urlencode view=COMPLETE --data-urlencode pageSize=100 |
  jq -r '.traces[]?.spans[]?.name | select(test("agent_run|call_llm|execute_tool|invocation"))' | sort | uniq -c
gcloud alpha agent-registry agents list --location="$LOCATION" --project="$PROJECT_ID" --format='value(displayName)'
