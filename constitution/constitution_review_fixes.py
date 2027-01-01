# constitution_review.sh から呼ぶ。
# 引数なし: この回の答え（JSON Lines、stdin）から「直す」の答えを TSV（id、今の文、直した文）で出す。同じ行を何度も直したら最後のもの。
# edits: その TSV（stdin）を、constitution_edit.sh に渡す直し方（JSON Lines）にする。今の文が答えたときと違えば、そこで止まる。
import json, sys

if len(sys.argv) == 1:
    fixes = {}
    for l in sys.stdin:
        a = json.loads(l) if l.strip() else {}
        if a.get("answer") == "fix" and a.get("new_text"):
            fixes[a["id"]] = (a["text"], a["new_text"])
    for i, (old, new) in fixes.items():
        if "\t" in new or "\n" in new:
            sys.exit(f"constitution_review_fixes: {i}: the fix has a tab or a newline. Next: answer it again without them")
        print(f"{i}\t{old}\t{new}")
else:
    for l in sys.stdin:
        i, old, new = l.rstrip("\n").split("\t")
        print(json.dumps({"op": "text", "id": i, "old": old, "text": new}, ensure_ascii=False))
