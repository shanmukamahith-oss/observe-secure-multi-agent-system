#!/usr/bin/env bash
# Source this file in the selected, isolated project.
: "${PROJECT_ID:?Set PROJECT_ID}" "${LOCATION:?Set LOCATION}"
if [[ $(gcloud config get-value project 2>/dev/null) != "$PROJECT_ID" ]]; then
  echo 'Select the matching project before provisioning' >&2
  return 1
fi
export PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)')
export ORGANIZATION_ID=$(gcloud projects get-ancestors "$PROJECT_ID" --filter=type=organization --format='value(id)')
export API_ROOT="projects/$PROJECT_ID/locations/$LOCATION"
export BASE="https://$LOCATION-aiplatform.googleapis.com/v1/$API_ROOT/reasoningEngines"
export SERVICE=salesforce-agent
export PATH="$HOME/.local/bin:$PATH"
umask 077
apis=(observability cloudtrace telemetry apphub apptopology agentregistry cloudasset monitoring logging)
for i in "${!apis[@]}"; do apis[i]="${apis[i]}.googleapis.com"; done
gcloud services enable "${apis[@]}" --project="$PROJECT_ID" || return 1
enabled=$(gcloud services list --enabled --project="$PROJECT_ID" --format='value(config.name)')
for api in "${apis[@]}"; do grep -Fxq "$api" <<<"$enabled" || return 1; done
gcloud run services list --project="$PROJECT_ID" --region="$LOCATION" --format='value(metadata.name)'
curl -fsS -H "Authorization: Bearer $(gcloud auth print-access-token)" "$BASE" |
  jq -r '.reasoningEngines[]?.displayName'
