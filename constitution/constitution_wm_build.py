# constitution_wm_build.sh から呼ぶ。説明はそちらに書く。
import csv, hashlib, io, json, sys

data = sys.stdin.buffer.read()
sigs = list(csv.DictReader(open(sys.argv[2], encoding="utf-8"), delimiter="\t", quoting=csv.QUOTE_NONE))
last = sigs[-1] if sigs else None
signer = last["signer"] if last and last["sha256"] == hashlib.sha256(data).hexdigest() else None
rows = list(csv.DictReader(io.StringIO(data.decode("utf-8")), delimiter="\t", quoting=csv.QUOTE_NONE))
ids = [r["id"] for r in rows]
errors = [f"duplicate id: {i}" for i in sorted(set(ids)) if ids.count(i) > 1]
kept = [r for r in rows if r["kind"] in ("fact", "rule")]   # md・example は命題ではない。permit は LLint に型が無い
known = {r["id"] for r in kept}
for r in rows:
    if r["kind"] not in ("fact", "rule", "permit", "md", "example"):
        errors.append(f"{r['id']}: unknown kind: {r['kind']}")
    errors += [f"{r['id']}: unknown id in from: {s}" for s in (r["from"] or "").split("+") if s and s not in known]
if errors:
    sys.exit("constitution_wm_build: " + "; ".join(errors))

out = [{"kind": "meta", "name": sys.argv[1], "proposed_by": "AI (Claude Code)", "signed_by": signer,
        "note": ("憲法 CLAUDE.md の書き直し。" + (f"{last['date']} に {signer} が署名（{last['note']}）。" if signer else "AI の案（署名なし）。") + "正本は CLAUDE.md。規則は「目的に適うには X が要る」(requires)")},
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
if not signer:
    print("constitution_wm_build: not signed: the list differs from the last signature (or there is none). Next: have a human read the list and sign it again", file=sys.stderr)
print(f"constitution_wm_build: {'signed by ' + signer if signer else 'unsigned'}, {len(kept)} propositions, {len(graphs)} graphs. Next: give it to LLint (llint_meaning_check.sh) as the world model", file=sys.stderr)
