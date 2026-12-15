"""Small ADK integration point for an instrumented agent's startup hook."""
import os


def setup_telemetry():
    from google.adk.telemetry.google_cloud import get_gcp_exporters
    if not os.getenv("GOOGLE_CLOUD_PROJECT"):
        raise RuntimeError("Set GOOGLE_CLOUD_PROJECT for the selected workload")
    return get_gcp_exporters(enable_cloud_tracing=True)


def trace_summary(payload):
    """Summarize span names without exporting prompts, outputs or attributes."""
    from collections import Counter
    names = [s.get("name", "") for trace in payload.get("traces", [])
             for s in trace.get("spans", [])]
    return {label: sum(count for name, count in Counter(names).items() if label in name)
            for label in ("agent_run", "call_llm", "execute_tool")}
