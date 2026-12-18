# constitution_review_input.sh から呼ぶ。説明はそちらに書く。
import csv, json, sys

rows = list(csv.DictReader(sys.stdin, delimiter="\t", quoting=csv.QUOTE_NONE))
sections, props, supports = [], {}, {}
for r in rows:
    if r["kind"] == "md" and r["text"].startswith("## "):
        sections.append({"name": r["text"][3:].strip(), "ids": []})
    elif r["kind"] in ("rule", "fact", "permit"):
        if not sections:
            sections.append({"name": "前文", "ids": []})
        sections[-1]["ids"].append(r["id"])
        props[r["id"]] = {"kind": r["kind"], "text": r["text"], "see": r.get("see") or ""}
        if r["from"]:
            supports[r["id"]] = [x for x in r["from"].split("+") if x]
json.dump({"title": "JibunDev 憲法", "props": props, "sections": sections, "supports": supports}, sys.stdout, ensure_ascii=False)
print(f"constitution_review_input: {len(props)} propositions in {len(sections)} sections", file=sys.stderr)
