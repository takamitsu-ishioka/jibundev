# LifeLog(JSON Lines, stdin)を木にして stdout に出す。life_log_print.sh から呼ばれる。形式の説明もそちらにある。
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from life_log_core import WORDS, BadLog, load, mark, outline, unsigned  # noqa: E402


def tree(nodes):
    print("● 通った道  ✓ 終えた  ○ 未探索  ✕ 棄却  ・ 観測したこと  ⚡ 前提破壊（＝ここから戻った）  ？ 遷移の提案（ヒトの判断待ち）\n")

    def walk(i, lead, branch, below):
        x = nodes[i]
        print(f"{lead}{branch}{mark(x)} {x['title']}" + ("  〔上の枝が棄却されたので、行けない〕" if x["cut"] else ""))
        inner = lead + below + ("│ " if x["children"] else "  ")
        for p in x["premises"]:
            print(f"{inner}前提{'（後から見えた）' if p in x['hidden'] else ''}: {p}")
        for day, what, reason in x["history"]:
            if reason:
                print(f"{inner}{'⚡ ' if what == 'break' else ''}{day[:16].replace('T', ' ')} {WORDS[what]}: {reason}")
        if x["proposed"]:
            print(f"{inner}？ {WORDS[x['proposed'][0]]}の提案: {x['proposed'][1]}")
        for k, c in enumerate(x["children"]):
            last = k == len(x["children"]) - 1
            walk(c, lead + below, "└ " if last else "├ ", "  " if last else "│ ")

    for i, x in nodes.items():
        if x["parent"] is None:
            walk(i, "", "", "")


def path(nodes, i):
    names = []
    while i is not None:
        names.append(nodes[i]["title"])
        i = nodes[i]["parent"]
    return " > ".join(t if len(t) <= 24 else t[:23] + "…" for t in reversed(names[1:]))


def leaves(nodes):
    ends = [(i, x) for i, x in nodes.items() if not x["children"] or x["status"] == "abandoned" or x["proposed"]]
    ends = [(i, x) for i, x in ends if not x["cut"]]
    for title, want in (("？ 遷移の提案（ヒトの判断待ち）", lambda x: x["proposed"]),
                        ("○ 未探索（まだ行ける）", lambda x: x["status"] == "open" and not x["proposed"] and mark(x) != "・"),
                        ("● 通ったが、次の候補がまだ書かれていない", lambda x: x["status"] in ("chosen", "done") and not x["proposed"]),
                        ("✕ 棄却", lambda x: x["status"] == "abandoned")):
        found = [(i, x) for i, x in ends if want(x)]
        print(f"{title}: {len(found)}")
        for i, x in found:
            print(f"  {mark(x)} {x['title']}")
            if path(nodes, i):
                print(f"      {path(nodes, i)}")
            if x["proposed"]:
                print(f"      {WORDS[x['proposed'][0]]}の提案: {x['proposed'][1]}")
            if x["status"] == "abandoned" and x["history"][-1][2]:
                day, what, reason = x["history"][-1]
                print(f"      {'⚡ ' if what == 'break' else ''}{WORDS[what]}: {reason}")
        print()


try:
    nodes = load(sys.stdin)
    if not nodes and sys.argv[1] != "json":
        raise BadLog("empty log")
except BadLog as x:
    sys.exit(f"life_log_print: {x}\nNext: append a corrected event, or fix that line, then rerun.")
if sys.argv[1] == "json":
    json.dump(outline(nodes), sys.stdout, ensure_ascii=False)
    print()
else:
    (tree if sys.argv[1] == "tree" else leaves)(nodes)
print(f"life_log_print: {len(nodes)} nodes" + (f". {unsigned[0]} judgements do not say who judged" if unsigned[0] else ""), file=sys.stderr)
