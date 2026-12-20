# constitution_source_import.sh・constitution_source_export.sh から呼ぶ。S 式の正本の形は、ここだけで決める。
#   (CONSTITUTION (SECTION ("章") 行 ...) ...)
#   行 = (NAMED ("b18") 中身) か (NAMED ("g9") 中身 (SEE ("判例の名前")))
#   中身 = 命題 か (IF 前提 命題)。前提 = 命題 か (AND 命題 命題 ...)
#   命題 = (FACT 文)・(RULE 文)・(PERMIT 文)。命題でない行 = (MD 文)・(EXAMPLE 文)
#   文 = 語のまとまりの木 (PHRASE ...) か、まだ切っていない文 ("...")
# 名前は命題の外側に付ける。命題は中身が同じなら同じセルのままで、文を直しても「どの行を直したか」が分かる。
# 前提は番号で指さず、命題をもう一度書く（読み込むと同じセルになる）。どの行の命題とも一致しない前提は誤りとして止める。
import csv, io, sys
sys.path.insert(0, sys.argv[2])
from llint_sexpr import SexprError, children, is_terminal, label, leaf, node, parse_one, pretty, surface, to_string

KINDS = {"fact": "FACT", "rule": "RULE", "permit": "PERMIT", "md": "MD", "example": "EXAMPLE"}
NAMES = {v: k for k, v in KINDS.items()}
COLS = ["id", "sec", "kind", "from", "text", "see"]


def die(msg):
    sys.exit(f"constitution_source: {msg}. Next: fix the input; nothing was written")


def read_trees(path):
    with open(path, encoding="utf-8") as f:
        return dict(l.rstrip("\n").split("\t", 1) for l in f if l.strip())


def to_source(src, trees):
    rows = list(csv.DictReader(io.StringIO(src), delimiter="\t", quoting=csv.QUOTE_NONE))
    body = {}
    for r in rows:
        if r["kind"] not in KINDS or r["id"] in body:
            die(f"unknown kind or duplicate id: {r['id']}")
        t = parse_one(trees[r["text"]]) if r["text"] in trees else leaf(r["text"])
        if surface(t) != r["text"]:
            die(f"the tree does not read back as the sentence: {r['id']}")
        body[r["id"]] = node(KINDS[r["kind"]], [t])
    secs = []
    for r in rows:
        b = body[r["id"]]
        if r["from"]:
            ids = r["from"].split("+")
            if any(i not in body for i in ids):
                die(f"unknown id in from: {r['id']}")
            b = node("IF", [body[ids[0]] if len(ids) == 1 else node("AND", [body[i] for i in ids]), b])
        if not secs or secs[-1][0] != r["sec"]:
            secs.append((r["sec"], []))
        secs[-1][1].append(node("NAMED", [leaf(r["id"]), b] + ([node("SEE", [leaf(r["see"])])] if r["see"] else [])))
    return node("CONSTITUTION", [node("SECTION", [leaf(s)] + k) for s, k in secs])


def to_rows(t):
    if label(t) != "CONSTITUTION":
        die("expected (CONSTITUTION ...)")
    items = []
    for s in children(t):
        if label(s) != "SECTION" or not children(s) or not is_terminal(children(s)[0]):
            die('expected (SECTION ("name") ...)')
        for n in children(s)[1:]:
            k = children(n)
            if label(n) != "NAMED" or len(k) not in (2, 3) or not is_terminal(k[0]) or (len(k) == 3 and label(k[2]) != "SEE"):
                die(f'expected (NAMED ("id") body): {to_string(n)[:60]}')
            premise, b = children(k[1]) if label(k[1]) == "IF" and len(children(k[1])) == 2 else (None, k[1])
            if label(b) not in NAMES or len(children(b)) != 1:
                die(f"unknown body in {k[0][0]}")
            items.append((k[0][0], children(s)[0][0], premise, b, children(k[2])[0][0] if len(k) == 3 else ""))
    who, used = {}, set()
    for i, _, _, b, _ in items:
        if i in used:
            die(f"the same name appears twice: {i}")
        used.add(i)
        if label(b) in ("MD", "EXAMPLE"):   # 命題でない行（区切り線など）は、同じものが何度出てもよい
            continue
        if to_string(b) in who:
            die(f"the same proposition appears twice: {who[to_string(b)]} and {i}")
        who[to_string(b)] = i
    out = []
    for i, sec, premise, b, see in items:
        ps = [] if premise is None else children(premise) if label(premise) == "AND" else [premise]
        for p in ps:
            if to_string(p) not in who:
                die(f"a premise of {i} is not a proposition of any row (was only one of the two places edited?): {surface(p)}")
        out.append({"id": i, "sec": sec, "kind": NAMES[label(b)], "from": "+".join(who[to_string(p)] for p in ps),
                    "text": surface(b), "see": see, "tree": children(b)[0]})
    return out


try:
    src = sys.stdin.buffer.read().decode("utf-8")
    if sys.argv[1] == "import":
        print(pretty(to_source(src, read_trees(sys.argv[3]))))
    else:
        rows = to_rows(parse_one(src))
        if sys.argv[3] == "tsv":
            print("\t".join(COLS))
            for r in rows:
                print("\t".join(r[c] for c in COLS))
        else:
            for r in rows:
                if not is_terminal(r["tree"]):
                    print(r["text"] + "\t" + to_string(r["tree"]))
except SexprError as e:
    die(str(e))
