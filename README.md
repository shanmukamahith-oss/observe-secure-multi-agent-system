# Observe and secure a multi-agent system

A GitHub agent on Gemini Enterprise Agent Runtime and a Salesforce specialist on Cloud Run have different discovery and telemetry requirements. This project connects those inventories and reduces a runtime service account's permissions without removing its ability to call Gemini or export telemetry.

```mermaid
flowchart LR
  A[GitHub agent] --> M[GitHub MCP]
  A --> H[App Hub]
  S[Salesforce on Cloud Run] --> R[Agent Registry]
  M --> R
  A --> T[Cloud Trace]
  S --> T
  H --> G[Agent Topology]
  R --> G
  T --> G
  S --> I[Policy Analyzer and IAM]
```

## Engineering walkthrough

| Step | Implementation | Verification |
| --- | --- | --- |
| 1 | Enable nine observability and discovery APIs | Service activation succeeded |
| 2 | Inspect ADK OpenTelemetry exporters and grant Telemetry Traces Writer to the Cloud Run identity | The authenticated GitHub query returned the public google/adk-python URL |
| 3 | Inspect Agent Registry and App Hub | The managed workload was classified as AGENT |
| 4 | Scope Discovery Engine invocation to the Salesforce service and register its A2A card | The service was ready and its registry type was A2A_AGENT_CARD |
| 5 | Publish the GitHub MCP URL using JSON-RPC and no embedded tool spec | The MCP inventory listed github-mcp |
| 6 | Cross-check the inventory with recent spans | The trace read returned no spans during the initial checks. A populated graph remains unverified |
| 7 | Inspect the Security dashboard and service account roles | No dashboard finding had appeared. The live policy already included Editor |
| 8 | Analyze the runtime principal with resource expansion | The query returned 138 distinct resources across the analyzed bindings |
| 9 | Confirm the four narrow roles before removing Editor | Live IAM returned exactly Vertex AI User, Cloud Trace Agent, Logs Writer and Telemetry Traces Writer |

**All six graded checks passed for 100/100.** The dashboard and topology aggregate data asynchronously. Registry presence alone does not prove runtime communication.

## Reproduce

Use a dedicated Google Cloud project, Python 3.12, Bash, jq, curl, Google Cloud CLI with alpha commands, and Agents CLI. The live exercise used the supplied GitHub and Salesforce agent projects and their deployment manifests. Use an authorized fleet with the same names and enable ADK's otel-gcp extra. Keep credentials in your deployment environment. These scripts cover the observability and security changes on top of that fleet.

```bash
python -m pip install pytest
python -m pytest -q
export PROJECT_ID=YOUR_PROJECT_ID LOCATION=YOUR_REGION
gcloud config set project "$PROJECT_ID"
source ./bootstrap.sh
ROOT="$PWD"
# Run the authenticated query from the agent workspace with its CLI manifest.
(cd "$HOME/agents/github-agent" && bash "$ROOT/trace.sh")
bash discover.sh
bash register-salesforce.sh
bash register-github.sh
bash topology.sh
bash inventory.sh
bash analyze.sh
# Review other workloads sharing the default service account before changing roles.
bash remediate.sh
bash inventory.sh
```

In Trace Explorer, inspect the last hour for agent_run, call_llm and execute_tool spans. Check the managed agent's Topology view and the AI Protection dashboard for discovery and risk signals. If Policy Analyzer temporarily reports a removed role, check live IAM and repeat the analysis after inventory refresh.

Use a dedicated service account in production. The remediation script checks the expected project and service identity, preserves unrelated bindings and verifies access before and after the change. No raw traces, downloaded cards, IAM exports, tenant identifiers or third-party credentials are stored here.
