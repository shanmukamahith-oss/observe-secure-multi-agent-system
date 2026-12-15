#!/usr/bin/env bash
set -euo pipefail
: "${PROJECT_ID:?}" "${SERVICE:?}" "${LOCATION:?}"
sa=$(gcloud run services describe "$SERVICE" --project="$PROJECT_ID" --region="$LOCATION" \
  --format='value(spec.template.spec.serviceAccountName)')
[[ -n $sa ]] || exit 2
gcloud asset analyze-iam-policy --project="$PROJECT_ID" --identity="serviceAccount:$sa" \
  --expand-resources --format=json |
  sed -n '/^\[/,$p' |
  jq '{bindings:length,editorBindings:([.[] | select(.policy.binding.role=="roles/editor")]|length),
       uniqueResources:([.[].ACLs[].resources[]?]|unique|length)}'
