from pathlib import Path
from telemetry import trace_summary


def test_no_data():
    assert sum(trace_summary({}).values()) == 0


def test_shape_only():
    data = {"traces": [{"spans": [
        {"name": "agent_run", "labels": {"body": "private message"}},
        {"name": "call_llm"}, {"name": "execute_tool search"}, {"name": "call_llm"},
    ]}]}
    assert trace_summary(data) == {"agent_run": 1, "call_llm": 2, "execute_tool": 1}


def test_role_order():
    source = (Path(__file__).parent / "remediate.sh").read_text()
    assert source.index("narrow=$(roles_for_service)") < source.index("remove-iam-policy-binding")
    assert source.index("remove-iam-policy-binding") < source.index("after=$(roles_for_service)")
    assert "--role=roles/editor" in source
