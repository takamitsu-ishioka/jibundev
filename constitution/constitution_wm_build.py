# constitution_wm_build.sh から呼ぶ。説明はそちらに書く。
import csv, json, sys

rows = list(csv.DictReader(sys.stdin, delimiter="\t", quoting=csv.QUOTE_NONE))
ids = [r["id"] for r in rows]
errors = [f"duplicate id: {i}" for i in sorted(set(ids)) if ids.count(i) > 1]
kept = [r for r in rows if r["kind"] != "permit"]
known = {r["id"] for r in kept}
for r in rows:
    if r["kind"] not in ("fact", "rule", "permit"):
        errors.append(f"{r['id']}: unknown kind: {r['kind']}")
    errors += [f"{r['id']}: unknown id in from: {s}" for s in (r["from"] or "").split("+") if s and s not in known]
if errors:
    sys.exit("constitution_wm_build: " + "; ".join(errors))

out = [{"kind": "meta", "name": sys.argv[1], "proposed_by": "AI (Claude Code)", "signed_by": None,
        "note": "憲法 CLAUDE.md の書き直しの案。正本は CLAUDE.md。規則は「目的に適うには X が要る」(requires)"},
       {"kind": "prop", "id": "goal", "text": "目的に適う", "conf": 0.0}]
out += [{"kind": "prop", "id": r["id"], "text": r["text"], "conf": 1.0 if r["kind"] == "fact" else 0.0} for r in kept]
graphs = []
def graph(kind, members):
    graphs.append({"kind": "graph", "id": f"g_{len(graphs) + 1}", "type": kind, "members": members})
    return graphs[-1]["id"]
for r in kept:
    if r["kind"] == "rule":
        graph("requires", ["goal", r["id"]])
    if r["from"]:
        src = r["from"].split("+")
        graph("supports", [src[0] if len(src) == 1 else graph("and", src), r["id"]])
for x in out + graphs:
    print(json.dumps(x, ensure_ascii=False))
for r in rows:
    if r["kind"] == "permit":
        print(f"constitution_wm_build: not in the .wm (permission): {r['id']} {r['text']}", file=sys.stderr)
print(f"constitution_wm_build: {len(kept)} propositions, {len(graphs)} graphs. Next: give it to LLint (llint_meaning_check.sh) as the world model", file=sys.stderr)
