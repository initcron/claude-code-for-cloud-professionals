# agent/test_watchdog.py: offline checks for the watchdog (no model call, no AWS).
# Run: python3 -m pytest -q agent/test_watchdog.py   or   python3 agent/test_watchdog.py
import asyncio, copy, json, sys
from pathlib import Path
import jsonschema
sys.path.insert(0, str(Path(__file__).resolve().parent))
import watchdog as w

HERE = Path(__file__).resolve().parent
SAMPLE = json.loads((HERE / "sample-report.json").read_text())

def deny(cmd):
    r = asyncio.run(w.bash_guard({"tool_input": {"command": cmd}}, "t1", None))
    return r.get("hookSpecificOutput", {}).get("permissionDecision") == "deny"

def test_schema_accepts_sample():
    w.validate(SAMPLE)

def test_schema_rejects_drift_without_evidence():
    bad = copy.deepcopy(SAMPLE); del bad["drift"][0]["evidence"]
    try: w.validate(bad)
    except jsonschema.ValidationError: return
    raise AssertionError("missing evidence should fail")

def test_schema_rejects_unknown_severity():
    bad = copy.deepcopy(SAMPLE); bad["drift"][0]["severity"] = "urgent"
    try: w.validate(bad)
    except jsonschema.ValidationError: return
    raise AssertionError("unknown severity should fail")

def test_summary_is_ten_lines_or_fewer():
    big = copy.deepcopy(SAMPLE); big["drift"] = big["drift"] * 25
    assert len(w.summary(big).splitlines()) <= 10

def test_bash_guard():
    assert not deny("terraform plan -detailed-exitcode -out=tfplan")
    assert not deny("terraform show -json tfplan")
    assert deny("terraform apply -auto-approve")
    assert deny("rm -rf .")
    # Known limit, as chapter 4 warned: prefix matching lets a chained command through.
    assert not deny("terraform plan; terraform apply -auto-approve")

def test_options_build():
    o = w.make_options()
    assert o.permission_mode == "dontAsk" and "Write" in o.disallowed_tools

if __name__ == "__main__":
    n = 0
    for name, fn in list(globals().items()):
        if name.startswith("test_"):
            fn(); n += 1; print("ok", name)
    print(f"{n} passed")
