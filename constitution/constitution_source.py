# constitution_source_import.sh・constitution_source_export.sh・constitution_edit.sh・constitution_source_cut.sh から呼ぶ。憲法の正本（constitution.sexpr）の形は、ここだけで決める。
#   (CONSTITUTION (SECTION ("章") 行 ...) ...)
#   行 = (NAMED ("b18") 中身) か (NAMED ("g9") 中身 (SEE ("判例の名前")))
#   中身 = 命題 か (IF 前提 命題)。前提 = 命題 か (AND 命題 命題 ...)
#   命題 = (FACT 文)・(RULE 文)・(PERMIT 文)。命題でない行 = (MD 文)・(EXAMPLE 文)
#   文 = 語のまとまりの木 (PHRASE ...) か、まだ切っていない文 ("...")
# 名前は命題の外側に付ける。命題は中身が同じなら同じセルのままで、文を直しても「どの行を直したか」が分かる。
# 前提は番号で指さず、命題をもう一度書く（読み込むと同じセルになる）。どの行の命題とも一致しない前提は誤りとして止める。
# S 式の読み書きは LLint のものを使わず、ここに持つ。LLint が無い環境でも憲法を確かめられるようにするため。
#   同じに読み書きできることは、constitution_source_test.sh で LLint の C++ の芯と突き合わせて確かめる。
import csv, io, json, re, sys


class SexprError(Exception):
    pass


class Sym(str):
    """裸で書く名前。文は str で、"..." と書く。"""


TOKEN = re.compile(r'\s*(?:(\()|(\))|"((?:[^"\\]|\\.)*)"|([^\s()"]+))')
is_terminal = lambda t: not isinstance(t[0], Sym)
label = lambda t: None if is_terminal(t) else str(t[0])
children = lambda t: [] if is_terminal(t) else t[1:]
leaf = lambda text: [str(text)]
node = lambda name, kids: [Sym(name)] + list(kids)


def parse_one(src):
    src, pos, stack, out = src.strip(), 0, [], []
    while pos < len(src):
        m = TOKEN.match(src, pos)
        if not m:
            raise SexprError(f"unexpected text: {src[pos:pos + 20]!r}")
        pos = m.end()
        opened, closed, text, name = m.groups()
        if opened:
            stack.append([])
        elif closed:
            if not stack:
                raise SexprError("an extra )")
            n = stack.pop()
            if not n or (is_terminal(n) and len(n) != 1) or any(not isinstance(c, list) for c in n[1:]):
                raise SexprError(f"a malformed node before: {src[pos:pos + 40]!r}")
            (stack[-1] if stack else out).append(n)
        elif not stack:
            raise SexprError(f"text outside ( ): {(text or name)[:20]!r}")
        else:
            stack[-1].append(text.replace('\\"', '"') if text is not None else Sym(name))
    if stack or len(out) != 1:
        raise SexprError("a missing )" if stack else "expected exactly one (CONSTITUTION ...)")
    return out[0]


def atom(a):
    return str(a) if isinstance(a, Sym) else '"' + a.replace('"', '\\"') + '"'


def to_string(t):
    return "(" + " ".join([atom(t[0])] + [to_string(c) for c in t[1:]]) + ")"


def pretty(t, depth=0):
    pad, kids = "  " * depth, children(t)
    if is_terminal(t) or (len(kids) == 1 and is_terminal(kids[0])):
        return pad + to_string(t)
    return "\n".join([pad + "(" + atom(t[0])] + [pretty(c, depth + 1) for c in kids] + [pad + ")"])


def surface(t):
    """木の語をつないで文に戻す。英数字どうしの間だけ空白を補う。"""
    words, out = (lambda f: f(f, t))(lambda f, x: [x[0]] if is_terminal(x) else [w for c in x[1:] for w in f(f, c)]), ""
    for w in words:
        out += (" " if re.search(r"[A-Za-z0-9]$", out) and re.match(r"[A-Za-z0-9]", w) else "") + w
    return out


KINDS = {"fact": "FACT", "rule": "RULE", "permit": "PERMIT", "md": "MD", "example": "EXAMPLE"}
NAMES = {v: k for k, v in KINDS.items()}
COLS = ["id", "sec", "kind", "from", "text", "see"]


def die(msg):
    sys.exit(f"constitution_source: {msg}. Next: fix the input; nothing was written")


def read_trees(path):
    with open(path, encoding="utf-8") as f:
        return dict(l.rstrip("\n").split("\t", 1) for l in f if l.strip())


def list_rows(src):
    return [{c: r.get(c) or "" for c in COLS} for r in csv.DictReader(io.StringIO(src), delimiter="\t", quoting=csv.QUOTE_NONE)]


def to_source(rows, trees):
    body = {}
    for r in rows:
        if r["kind"] not in KINDS or r["id"] in body:
            die(f"unknown kind or duplicate id: {r['id']}")
        if not r["id"] or not r["text"]:
            die(f"an empty id or sentence: {r}")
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
        who.setdefault(to_string(b), []).append(i)
    out = []
    for i, sec, premise, b, see in items:
        ps = [] if premise is None else children(premise) if label(premise) == "AND" else [premise]
        for p in ps:
            if to_string(p) not in who:
                die(f"a premise of {i} is not a proposition of any row (was only one of the two places edited?): {surface(p)}")
            if len(who[to_string(p)]) > 1:
                die(f"a premise of {i} is the same sentence in two rows ({' and '.join(who[to_string(p)])}), so it is not clear which one supports it")
        out.append({"id": i, "sec": sec, "kind": NAMES[label(b)], "from": "+".join(who[to_string(p)][0] for p in ps),
                    "text": surface(b), "see": see, "tree": children(b)[0]})
    return out


def write(rows, trees):
    """行の並びを正本の形で出す。書いたものを読み戻し、元の行と同じかを確かめてから出す。"""
    out = pretty(to_source(rows, trees))
    back = to_rows(parse_one(out))
    for a, b in zip(rows, back):
        if any(a[c] != b[c] for c in COLS):
            die(f"{a['id']} cannot be written as an S-expression (a \\ just before a quote, or at the end?)")
    print(out)


def edit(rows, lines):
    """直し方を 1 つずつ行に当てる。形の説明は constitution_edit.sh。"""
    for n, l in enumerate(lines, 1):
        if not l.strip():
            continue
        try:
            e = json.loads(l)
            op, ids = e["op"], [r["id"] for r in rows]
            if op == "put":
                new = {c: e["row"].get(c) or "" for c in COLS}
                if any(not isinstance(v, str) or "\t" in v or "\n" in v for v in new.values()):
                    die(f"edit {n}: a value has a tab or a newline, or is not text")
                if new["id"] in ids:
                    rows[ids.index(new["id"])] = new
                elif e["after"] is None:
                    rows.insert(0, new)
                else:
                    rows.insert(ids.index(e["after"]) + 1, new)
                continue
            at = ids.index(e["id"])
            if op == "text":
                if e.get("old", rows[at]["text"]) != rows[at]["text"]:
                    die(f"edit {n}: {e['id']} changed after you read it")
                if "\t" in e["text"] or "\n" in e["text"]:
                    die(f"edit {n}: the sentence has a tab or a newline")
                rows[at] = dict(rows[at], text=e["text"])
            elif op == "rename":
                if e["to"] in ids:
                    die(f"edit {n}: {e['to']} is already used")
                swap = lambda i: e["to"] if i == e["id"] else i
                rows = [dict(r, id=swap(r["id"]), **{"from": "+".join(map(swap, r["from"].split("+")))}) for r in rows]
            elif op == "remove":
                del rows[at]
            else:
                die(f"edit {n}: unknown op: {op}")
        except (KeyError, TypeError, AttributeError, ValueError) as x:
            die(f"edit {n}: not a known edit, or no such id ({type(x).__name__}: {x})")
    return rows


def show(rows):
    return "\t".join(COLS) + "\n" + "".join("\t".join(r[c] for c in COLS) + "\n" for r in rows)


try:
    src = sys.stdin.buffer.read().decode("utf-8")
    if sys.argv[1] == "import":
        write(list_rows(src), read_trees(sys.argv[2]))
    elif sys.argv[1] == "edit":   # 今の正本の木が先。無い文だけ、渡された木を使う
        now = to_rows(parse_one(src))
        trees = {**read_trees(sys.argv[3]), **{r["text"]: to_string(r["tree"]) for r in now if not is_terminal(r["tree"])}}
        with open(sys.argv[2], encoding="utf-8") as f:
            write(edit([{c: r[c] for c in COLS} for r in now], f), trees)
    elif sys.argv[2] == "tsv":
        sys.stdout.write(show(to_rows(parse_one(src))))
    elif sys.argv[2] == "tree":
        for r in to_rows(parse_one(src)):
            if not is_terminal(r["tree"]):
                print(r["text"] + "\t" + to_string(r["tree"]))
    else:
        for r in to_rows(parse_one(src)):
            if is_terminal(r["tree"]) and r["kind"] in ("fact", "rule", "permit"):
                print(r["text"])
except (SexprError, UnicodeDecodeError) as e:
    die(str(e))
