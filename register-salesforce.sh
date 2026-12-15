#!/usr/bin/env bash
set -euo pipefail
: "${PROJECT_ID:?}" "${PROJECT_NUMBER:?}" "${LOCATION:?}" "${SERVICE:?}"
[[ $(gcloud config get-value project 2>/dev/null) == "$PROJECT_ID" ]] || exit 1
gcloud beta services identity create --service=discoveryengine.googleapis.com --project="$PROJECT_ID" --quiet
discovery="service-$PROJECT_NUMBER@gcp-sa-discoveryengine.iam.gserviceaccount.com"
args=(--region="$LOCATION" --project="$PROJECT_ID")
gcloud run services add-iam-policy-binding "$SERVICE" "${args[@]}" \
  --role=roles/run.invoker --member="serviceAccount:$discovery" --format=none
url=$(gcloud run services describe "$SERVICE" "${args[@]}" --format='value(status.url)')
[[ $url == https://*.run.app ]] || exit 2
card=$(mktemp)
trap 'rm -f "$card"' EXIT
for path in /a2a/app/.well-known/agent-card.json /.well-known/agent-card.json; do
  if curl -fsS -H "Authorization: Bearer $(gcloud auth print-identity-token)" "$url$path" -o "$card" &&
    jq -e '.name and (.skills|type=="array")' "$card" >/dev/null; then break; fi
done
jq -e '.name and (.skills|type=="array")' "$card" >/dev/null
gcloud alpha agent-registry services create salesforce-agent --project="$PROJECT_ID" --location="$LOCATION" \
  --display-name=salesforce-agent --agent-spec-type=a2a-agent-card --agent-spec-content="$(jq -c . "$card")"
gcloud alpha agent-registry services describe salesforce-agent --location="$LOCATION" \
  --project="$PROJECT_ID" --format='value(agentSpec.type)'
