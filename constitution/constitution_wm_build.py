# constitution_wm_build.sh から呼ぶ。説明はそちらに書く。
import csv, hashlib, io, json, sys

data = sys.stdin.buffer.read()
rows = list(csv.DictReader(io.StringIO(data.decode("utf-8")), delimiter="\t", quoting=csv.QUOTE_NONE))
# 1 行ずつの署名: 行ごとに、最後に認めた文（ok ならその時の文、fix ならヒトが書いた文）が今の文と同じか（LLint の llint_review_lib.py と同じ決まり）
sha = lambda t: hashlib.sha256(t.encode("utf-8")).hexdigest()
accepted = {}
for l in open(sys.argv[2], encoding="utf-8"):
    a = json.loads(l) if l.strip() else {}
    if a.get("answer") == "ok":
        accepted[a["id"]] = (a["text"], a["signer"], a["ts"][:10])
    elif a.get("answer") == "fix" and a.get("new_text"):
        accepted[a["id"]] = (a["new_text"], a["signer"], a["ts"][:10])
props = [r for r in rows if r["kind"] in ("fact", "rule", "permit")]
unaccepted = [r["id"] for r in props if r["id"] not in accepted or sha(accepted[r["id"]][0]) != sha(r["text"])]
signers = sorted({accepted[r["id"]][1] for r in props if r["id"] in accepted})
signer = ", ".join(signers) if not unaccepted else None
last_date = max((accepted[r["id"]][2] for r in props if r["id"] in accepted), default="")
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
        "note": ("憲法 CLAUDE.md の書き直し。" + (f"{signer} が 1 行ずつ認めた（最後は {last_date}）。" if signer else "AI の案（認められていない行がある）。") + "正本は署名した一覧（constitution.tsv）。規則は「目的に適うには X が要る」(requires)")},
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
    print(f"constitution_wm_build: not signed: {len(unaccepted)} rows not accepted ({' '.join(unaccepted[:8])}{' ...' if len(unaccepted) > 8 else ''}). Next: constitution/constitution_review.sh", file=sys.stderr)
print(f"constitution_wm_build: {'signed by ' + signer if signer else 'unsigned'}, {len(kept)} propositions, {len(graphs)} graphs. Next: give it to LLint (llint_meaning_check.sh) as the world model", file=sys.stderr)
