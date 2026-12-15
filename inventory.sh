#!/usr/bin/env bash
set -euo pipefail
: "${PROJECT_ID:?}" "${SERVICE:?}" "${LOCATION:?}"
sa=$(gcloud run services describe "$SERVICE" --project="$PROJECT_ID" --region="$LOCATION" \
  --format='value(spec.template.spec.serviceAccountName)')
[[ -n $sa ]] || exit 2
gcloud projects get-iam-policy "$PROJECT_ID" --format=json |
  jq -r --arg m "serviceAccount:$sa" '.bindings[] | select(.members | index($m)) | .role' | sort -u
printf 'Review the project security dashboard at https://console.cloud.google.com/agent-platform/security?project=%s\n' "$PROJECT_ID"
