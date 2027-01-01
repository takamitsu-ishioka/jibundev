# constitution_mine_update.sh（merge）と constitution_mine_choose.sh（items・apply）から呼ぶ。説明はそちらに書く。
# 読む一覧は正本から取り出したもの。書くのは一覧ではなく、正本への直し方（edits.jsonl。constitution_edit.sh が当てる）。
# conflicts.json: {id: {"before": 元の行 | null, "theirs": 作者の新しい行 | null}}。null は、その行が無いこと。利用者の行は一覧にあるものを使う。
import csv, hashlib, json, os, sys

F = ["id", "sec", "kind", "from", "text", "see"]


def load(path):
    with open(path, encoding="utf-8", newline="") as f:
        rows = [{k: r.get(k) or "" for k in F} for r in csv.DictReader(f, delimiter="\t", quoting=csv.QUOTE_NONE)]
    ids = [r["id"] for r in rows]
    if len(ids) != len(set(ids)) or "" in ids:
        sys.exit(f"constitution_mine_merge: {path}: an id is empty or used twice. Next: fix the list")
    return {r["id"]: r for r in rows}


EDITS = []


def save(out):
    with open(os.path.join(out, "edits.jsonl"), "w", encoding="utf-8") as f:
        f.writelines(json.dumps(e, ensure_ascii=False) + "\n" for e in EDITS)


def dump(path, obj):
    with open(path, "w", encoding="utf-8") as f:
        f.write(json.dumps(obj, ensure_ascii=False) + "\n")


def put(rows, new, order):
    """rows（利用者の並び）に new を入れる。同じ id があればその場所、無ければ作者の並び order での直前の行の後ろ。"""
    ids = [r["id"] for r in rows]
    if new["id"] in ids:
        rows[ids.index(new["id"])] = new
        EDITS.append({"op": "put", "after": None, "row": new})
        return
    prev = [i for i in order[:order.index(new["id"])] if i in ids] if new["id"] in order else ids
    rows.insert(ids.index(prev[-1]) + 1 if prev else 0, new)
    EDITS.append({"op": "put", "after": prev[-1] if prev else None, "row": new})


def drop(rows, i):
    if any(r["id"] == i for r in rows):
        EDITS.append({"op": "remove", "id": i})
    return [r for r in rows if r["id"] != i]


def merge(base_p, mine_p, theirs_p, conf_p, out):
    b, m, t = load(base_p), load(mine_p), load(theirs_p)
    conf = json.load(open(conf_p, encoding="utf-8"))
    # 両方が、同じ id で別の行を足した: 別々の命題なので、利用者の行の id を変えて両方残す
    for i in [i for i in m if i not in b and i in t and m[i] != t[i]]:
        n = "my_" + i
        while n in m or n in t: n = "my_" + n
        m = {(n if k == i else k): dict(r, id=n if k == i else k, **{"from": "+".join(n if x == i else x for x in r["from"].split("+"))}) for k, r in m.items()}
        EDITS.append({"op": "rename", "id": i, "to": n})
        print(f"constitution_mine_merge: your row {i} is now {n}, because the author added another {i}", file=sys.stderr)
    rows, order = list(m.values()), list(t)
    took = 0
    for i in list(t) + [i for i in b if i not in t]:
        bi, mi, ti = b.get(i), m.get(i), t.get(i)
        if mi == ti:
            conf.pop(i, None)
        elif ti == bi:
            continue
        elif i in conf and ti == conf[i]["before"]:   # 作者が元の行に戻した: 選ぶ必要が無くなった
            del conf[i]
        elif mi == bi:
            took += 1
            if ti: put(rows, ti, order)
            else: rows = drop(rows, i)
        else:
            conf[i] = {"before": conf.get(i, {}).get("before", bi), "theirs": ti}
    save(out)
    dump(os.path.join(out, "conflicts.json"), conf)
    print(f"constitution_mine_merge: {took} rows taken from the author, {len(conf)} rows for you to choose", file=sys.stderr)


def items(mine_p, conf_p):
    m, conf = load(mine_p), json.load(open(conf_p, encoding="utf-8"))
    text = lambda r: r["text"] if r else None
    print(json.dumps({"title": "憲法", "items": [{"id": i, "place": (c["theirs"] or m.get(i) or c["before"])["sec"], "before": text(c["before"]), "mine": text(m.get(i)), "theirs": text(c["theirs"])}
                                               for i, c in conf.items()]}, ensure_ascii=False))


def apply(mine_p, conf_p, ans_p, out):
    m, conf = load(mine_p), json.load(open(conf_p, encoding="utf-8"))
    rows, signed = list(m.values()), []
    for l in open(ans_p, encoding="utf-8"):
        a = json.loads(l)
        i, ch = a["id"], a["choice"]
        if i not in conf or ch not in ("mine", "theirs", "own"):
            continue
        new = conf[i]["theirs"] if ch == "theirs" else m.get(i)
        if ch == "own":
            new = dict(m.get(i) or conf[i]["theirs"], text=a["text"])
        if new: put(rows, new, [])
        else: rows = drop(rows, i)
        del conf[i]
        if new:
            signed.append({"ts": a["ts"], "signer": a["signer"], "doc": "憲法", "id": i, "sha256": hashlib.sha256(new["text"].encode()).hexdigest(), "text": new["text"], "answer": "ok"})
    save(out)
    dump(os.path.join(out, "conflicts.json"), conf)
    with open(os.path.join(out, "accept.jsonl"), "a", encoding="utf-8") as f:
        f.writelines(json.dumps(r, ensure_ascii=False) + "\n" for r in signed)


{"merge": merge, "items": items, "apply": apply}[sys.argv[1]](*sys.argv[2:])
