#!/usr/bin/env bash
set -euo pipefail
: "${PROJECT_ID:?}" "${SERVICE:?}" "${LOCATION:?}" "${BASE:?}"
[[ "$PROJECT_ID" == "$(gcloud config get-value project 2>/dev/null)" ]] || exit 1
sa=$(gcloud run services describe "$SERVICE" --project="$PROJECT_ID" --region="$LOCATION" \
  --format='value(spec.template.spec.serviceAccountName)')
[[ -n $sa ]] || exit 2
gcloud projects add-iam-policy-binding "$PROJECT_ID" --member="serviceAccount:$sa" \
  --role=roles/telemetry.tracesWriter --condition=None --format=none
engine=$(curl -fsS -H "Authorization: Bearer $(gcloud auth print-access-token)" "$BASE" |
  jq -er '[.reasoningEngines[]?|select(.displayName|test("^github[-_]agent$";"i"))] |
      if length==1 then .[0].name else error("Expected one GitHub agent") end')
agents-cli run --url "https://$LOCATION-aiplatform.googleapis.com/v1/$engine" \
  --mode adk --app-name app 'Find the public repository google/adk-python and give its URL.'
