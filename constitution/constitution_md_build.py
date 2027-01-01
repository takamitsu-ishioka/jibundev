# constitution_md_build.sh から呼ぶ。説明はそちらに書く。
import csv, sys

rows = list(csv.DictReader(sys.stdin, delimiter="\t", quoting=csv.QUOTE_NONE))
out, prev = [], None
def sentence(r):
    t = r["text"] + (f"（判例: {r['see']}）" if r.get("see") else "")
    return t if t.endswith("。") else t + "。"
for n, r in enumerate(rows, 2):
    k = r["kind"]
    if k == "md":
        if out and out[-1] != "":
            out.append("")
        out += [r["text"], ""]
    elif k in ("rule", "fact", "permit"):
        out.append("- " + sentence(r))
    elif k == "example":
        if prev not in ("rule", "fact", "permit", "example"):
            sys.exit(f"constitution_md_build: line {n}: an example must follow a list item. Next: move it in constitution.sexpr")
        out.append("  - 例: " + sentence(r))
    else:
        sys.exit(f"constitution_md_build: line {n}: unknown kind: {k}. Next: fix constitution.sexpr")
    prev = k
while out and out[-1] == "":
    out.pop()
print("<!-- 正本 constitution/constitution.sexpr から constitution_build.sh で作ったもの。直接書き換えず、正本を constitution_edit.sh で直す -->\n")
print("\n".join(out))
print(f"constitution_md_build: {len(rows)} rows. Next: compare with the current CLAUDE.md before replacing it", file=sys.stderr)
