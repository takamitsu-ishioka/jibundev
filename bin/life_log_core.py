# LifeLog を読んで木にする。life_log_print.py・life_log_append.py・life_log_explorer.py が使う。単独では動かさない。
# 形式の説明は life_log_print.sh にある。
import json

STATUSES = ("open", "chosen", "abandoned", "done")


class BadLog(Exception):
    pass


def fail(n, message):
    raise BadLog(f"line {n}: {message}" if n else message)


unsigned = [0]     # 判断した人が書かれていない判断の数(古い記録にある)


def judge(n, e):
    """誰が判断したか。AI の判断は、任せたヒトの名前が要る。"""
    if e.get("by") == "AI":
        if not e.get("entrusted_by"):
            fail(n, "by AI needs entrusted_by: the person who entrusted the judgement")
        return f"（判断: AI。{e['entrusted_by']}が任せた）"
    return f"（判断: {e['by']}）" if e.get("by") else ""


def read_events(stream):
    """[(行番号、出来事)]。取り消された出来事と、取り消しそのものは、None にする(番号がずれないように)"""
    events = []
    for n, line in enumerate(stream, 1):
        if not line.strip():
            continue
        try:
            e = json.loads(line)
        except json.JSONDecodeError as x:
            fail(n, f"invalid JSON: {x}")
        if not isinstance(e, dict):
            fail(n, "not an object")
        if e.get("op") == "undo":
            k = e.get("event")
            if type(k) is not int or not 1 <= k <= len(events) or events[k - 1] is None:
                fail(n, f"undo needs event: the number of an earlier event that is not undone yet: {k}")
            if not e.get("by"):
                fail(n, "undo needs by: the person who judged")
            judge(n, e)
            events[k - 1] = None
            events.append(None)
        else:
            events.append((n, e))
    return events


def load(stream):
    nodes = {}
    for number, event in enumerate(read_events(stream), 1):
        if event is None:
            continue
        n, e = event
        op, i, day = e.get("op"), e.get("id"), e.get("ts", "")
        if op == "add":
            if not i or i in nodes:
                fail(n, f"missing or duplicate id: {i}")
            if e.get("parent") is not None and e["parent"] not in nodes:
                fail(n, f"unknown parent (add it earlier): {e['parent']}")
            if not e.get("title"):
                fail(n, "missing title")
            nodes[i] = {"title": e["title"], "parent": e.get("parent"), "premises": list(e.get("premises", [])), "note": e.get("note"),
                        "link": e.get("link"), "status": "open", "history": [], "events": [number], "children": [], "hidden": set(), "proposed": None, "why": None}      # why: 提案の(前提、理由、その前提はもう壊れたと判断されたか)
            if e.get("parent") is not None:
                nodes[e["parent"]]["children"].append(i)
        elif op == "status":
            if i not in nodes:
                fail(n, f"unknown id: {i}")
            if e.get("status") not in STATUSES:
                fail(n, f"unknown status: {e.get('status')}")
            nodes[i].update(status=e["status"], proposed=None)      # どの判断も、提案への答えになる
            unsigned[0] += not e.get("by")
            nodes[i]["events"].append(number)
            nodes[i]["history"].append((day, e["status"], e.get("reason", "") + judge(n, e)))
        elif op in ("propose", "break"):
            ids, premise, reason = e.get("ids") or [], e.get("premise"), e.get("reason", "")
            to = "abandoned" if op == "break" else e.get("to")
            if not ids:
                fail(n, f"{op} needs ids")
            if to not in STATUSES:
                fail(n, f"propose needs to: one of {', '.join(STATUSES)}")
            if op == "break" and not (premise and e.get("by")):
                fail(n, "break needs a premise, and by: the person who judged")
            if premise and to != "abandoned":
                fail(n, "a premise goes only with to: abandoned")
            said = (f"「{premise}」 " if premise else "") + reason
            for i in ids:
                if i not in nodes:
                    fail(n, f"unknown id: {i}")
                if premise and premise not in nodes[i]["premises"]:      # 後から見えた前提
                    nodes[i]["premises"].append(premise)
                    nodes[i]["hidden"].add(premise)
                if op == "propose":
                    nodes[i].update(proposed=(to, said.strip()), why=(premise, reason, False))
                else:
                    nodes[i].update(status="abandoned", proposed=None)
                    nodes[i]["events"].append(number)
                    nodes[i]["history"].append((day, "break", said.strip() + judge(n, e)))
            if op == "break":       # 同じ前提に乗るほかの枝は、棄却せず、提案にとどめる。判断はヒトがする
                for x in nodes.values():
                    if premise in x["premises"] and x["status"] != "abandoned":
                        x.update(proposed=("abandoned", f"同じ前提「{premise}」が、ほかの枝で壊れた"), why=(premise, "", True))
        else:
            fail(n, f"unknown op: {op}")
    # 棄却した枝の下にあるものは、それ自身が棄却でなくても、もう行けない。これは計算で分かるので、記録しない
    for x in nodes.values():
        up = nodes.get(x["parent"])
        x["cut"] = up is not None and (up["cut"] or up["status"] == "abandoned")
    return nodes


def mark(x):
    if x["proposed"]:
        return "？"
    if x["status"] == "abandoned":
        return "✕"
    if x["status"] == "open" and x["title"].startswith("観測"):      # 見えたこと。試すかどうかを決めるものではない
        return "・"
    if x["status"] == "open" and not x["children"]:
        return "○"
    return "✓" if x["status"] == "done" else "●"


WORDS = {"open": "再開", "chosen": "採用", "abandoned": "棄却", "done": "完了", "break": "前提破壊"}


def outline(nodes):
    """画面と、ほかのプログラムのための形"""
    out = []
    for i, x in nodes.items():
        premise, reason, broken = x["why"] or (None, "", False)
        out.append({"id": i, "title": x["title"], "parent": x["parent"], "children": x["children"], "status": x["status"], "mark": mark(x), "event": x["events"][-1], "cut": x["cut"],
                    "note": x["note"], "link": x["link"], "premises": [{"text": p, "hidden": p in x["hidden"]} for p in x["premises"]],
                    "history": [{"ts": t, "what": w, "word": WORDS[w], "text": r} for t, w, r in x["history"]],
                    "proposed": x["proposed"] and {"to": x["proposed"][0], "word": WORDS[x["proposed"][0]], "text": x["proposed"][1], "premise": premise, "broken": broken}})
    return out
