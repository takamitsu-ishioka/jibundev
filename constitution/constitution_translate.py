# constitution_translate.sh から呼ぶ。stdin の一覧に訳（tr）を付ける。訳は claude -p に 1 度で頼む。
import json, re, subprocess, sys

lang = sys.argv[1]
doc = json.load(sys.stdin)


def sentence(p):
    return f"目的に適うには、{p['text']}ことが要る。" if p["kind"] == "rule" else p["text"] + "。"


items = {"title": doc["title"]}
for i, s in enumerate(doc["sections"]):
    items[f"s{i}"] = s["name"]
for pid, p in doc["props"].items():
    items[f"p:{pid}"] = sentence(p)

prompt = (
    f"次の JSON の各値を、言語コード {lang} の言語に訳してください。"
    "これは、ある人の AI 向けの規則（憲法）の 1 行ずつの文です。意味を変えず、短く、自然に訳します。"
    "キーはそのまま残し、値だけを訳した JSON オブジェクトを 1 つだけ出してください。説明やコードの囲みは付けません。\n\n"
    + json.dumps(items, ensure_ascii=False, indent=0)
)
print(f"constitution_translate: translating {len(items)} texts to {lang} with claude -p", file=sys.stderr)
r = subprocess.run(["claude", "-p", prompt], capture_output=True, text=True, timeout=600)
if r.returncode != 0:
    print(f"constitution_translate: claude -p failed (exit {r.returncode}): {r.stderr.strip()[:300]}", file=sys.stderr)
    print("Next: try again, or open the screen without translation", file=sys.stderr)
    sys.exit(1)
out = r.stdout.strip()
m = re.search(r"\{.*\}", out, re.S)
try:
    tr = json.loads(m.group(0)) if m else None
except json.JSONDecodeError:
    tr = None
missing = [k for k in items if not (isinstance(tr, dict) and isinstance(tr.get(k), str) and tr[k].strip())] if tr else list(items)
if missing:
    print(f"constitution_translate: the translation lacks {len(missing)} of {len(items)} texts (e.g. {missing[:3]})", file=sys.stderr)
    print("Next: try again, or open the screen without translation", file=sys.stderr)
    sys.exit(1)
doc["lang"] = lang
doc["tr"] = {
    "title": tr["title"].strip(),
    "sections": {s["name"]: tr[f"s{i}"].strip() for i, s in enumerate(doc["sections"])},
    "props": {pid: tr[f"p:{pid}"].strip() for pid in doc["props"]},
}
sys.stdout.reconfigure(encoding="utf-8")
json.dump(doc, sys.stdout, ensure_ascii=False)
print(f"constitution_translate: OK, {len(items)} texts in {lang}. Next: pass it to llint_view.sh or llint_review.sh", file=sys.stderr)
