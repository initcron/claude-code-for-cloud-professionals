# tools/x.py: summarise a Claude Code stream-json log (from the ch02 run sheet).
# Usage: python3 x.py run.jsonl > run.md
import json, sys
ms, log, res = set(), [], ""
for l in open(sys.argv[1]):
    try: d = json.loads(l)
    except Exception: continue
    t, m = d.get("type"), d.get("message")
    m = m if isinstance(m, dict) else {}
    ms.update(x for x in (d.get("model"), m.get("model")) if x)
    if t == "system" and d.get("subtype") != "init": log.append("SYSTEM " + json.dumps(d)[:300])
    for c in m.get("content") if isinstance(m.get("content"), list) else []:
        if c.get("type") == "tool_use": log.append("TOOL %s %s" % (c["name"], json.dumps(c.get("input"))[:250]))
        if c.get("type") == "tool_result":
            r = c.get("content"); r = r if isinstance(r, str) else json.dumps(r)
            log.append("  RESULT%s %s" % (" (error)" if c.get("is_error") else "", r.replace("\n", " ")[:300]))
    if t == "result": res = d.get("result", ""); ms.update((d.get("modelUsage") or {}).keys())
print(res, "\n---\nmodels served:", sorted(ms), "\n")
print("\n".join(log))
