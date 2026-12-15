#!/usr/bin/env bash
set -euo pipefail
: "${PROJECT_ID:?}" "${PROJECT_NUMBER:?}" "${SERVICE:?}" "${LOCATION:?}"
[[ "$(gcloud config get-value project 2>/dev/null)" == "$PROJECT_ID" ]] || exit 1
sa=$(gcloud run services describe "$SERVICE" --region="$LOCATION" --project="$PROJECT_ID" \
  --format='value(spec.template.spec.serviceAccountName)')
[[ "$sa" == "$PROJECT_NUMBER-compute@developer.gserviceaccount.com" ]] || exit 2
member="serviceAccount:$sa"
roles_for_service() {
  gcloud projects get-iam-policy "$PROJECT_ID" --format=json |
    jq -r --arg m "$member" '.bindings[]|select((.condition|not) and (.members|index($m)))|.role' | sort -u
}
required=(roles/aiplatform.user roles/telemetry.tracesWriter roles/logging.logWriter roles/cloudtrace.agent)
before=$(roles_for_service)
for role in "${required[@]}"; do
  if ! grep -Fxq "$role" <<<"$before"; then
    gcloud projects add-iam-policy-binding "$PROJECT_ID" --member="$member" --role="$role" --condition=None --format=none
  fi
done
narrow=$(roles_for_service)
for role in "${required[@]}"; do grep -Fxq "$role" <<<"$narrow" || exit 3; done
if grep -Fxq roles/editor <<<"$narrow"; then
  gcloud projects remove-iam-policy-binding "$PROJECT_ID" --member="$member" --role=roles/editor --condition=None --format=none
fi
after=$(roles_for_service)
printf '%s\n' "$after"
if grep -Fxq roles/editor <<<"$after"; then exit 4; fi
for role in "${required[@]}"; do grep -Fxq "$role" <<<"$after" || exit 5; done
