# constitution_review.sh から呼ぶ。
# 引数なし: この回の答え（JSON Lines、stdin）から「直す」の答えを TSV（id、今の文、直した文）で出す。同じ行を何度も直したら最後のもの。
# apply <fixes.tsv>: 一覧（constitution.tsv、stdin）の text を直した文に替えて stdout に出す。
import csv, json, sys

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
    fixes = {r[0]: (r[1], r[2]) for r in csv.reader(open(sys.argv[2], encoding="utf-8"), delimiter="\t", quoting=csv.QUOTE_NONE)}
    rd = csv.DictReader(sys.stdin, delimiter="\t", quoting=csv.QUOTE_NONE)
    w = csv.DictWriter(sys.stdout, fieldnames=rd.fieldnames, delimiter="\t", quoting=csv.QUOTE_NONE, quotechar=None, escapechar=None, lineterminator="\n")
    w.writeheader()
    for r in rd:
        if r["id"] in fixes:
            if r["text"] != fixes[r["id"]][0]:
                sys.exit(f"constitution_review_fixes: {r['id']}: the list changed after you answered. Next: run constitution_review.sh again")
            r["text"] = fixes[r["id"]][1]
        w.writerow(r)
