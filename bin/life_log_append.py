# LifeLog に書き足す。life_log_append.sh から呼ばれる。説明もそちらにある。
import datetime
import fcntl
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from life_log_core import BadLog, load  # noqa: E402

FIELDS = {"add": {"id", "parent", "title", "premises", "note", "link"}, "status": {"id", "status", "by", "entrusted_by", "reason"},
          "propose": {"ids", "to", "premise", "reason"}, "break": {"premise", "ids", "by", "entrusted_by", "reason"}, "undo": {"event", "by", "entrusted_by", "reason"}}


def checked(n, line):
    try:
        e = json.loads(line)
    except json.JSONDecodeError as x:
        raise BadLog(f"input line {n}: invalid JSON: {x}")
    if not isinstance(e, dict) or e.get("op") not in FIELDS:
        raise BadLog(f"input line {n}: op must be one of {', '.join(FIELDS)}")
    unknown = set(e) - FIELDS[e["op"]] - {"ts", "op"}
    if unknown:
        raise BadLog(f"input line {n}: unknown field for {e['op']}: {', '.join(sorted(unknown))}")
    for k, v in e.items():
        if k in ("premises", "ids"):
            ok = isinstance(v, list) and all(isinstance(t, str) and t.strip() for t in v)
        elif k == "event":
            ok = type(v) is int
        else:
            ok = isinstance(v, str) or (v is None and k in ("parent", "note", "link"))
        if not ok:
            raise BadLog(f"input line {n}: wrong kind of value: {k}")
    if e["op"] == "status" and not e.get("by"):
        raise BadLog(f"input line {n}: status needs by: the person who judged. Without a judgement, use propose")
    return {"ts": e.get("ts") or datetime.datetime.now().astimezone().isoformat(timespec="seconds"), **{k: v for k, v in e.items() if k != "ts"}}


path, dry = sys.argv[1], len(sys.argv) > 2
try:
    new = "".join(json.dumps(checked(n, line), ensure_ascii=False) + "\n" for n, line in enumerate(sys.stdin, 1) if line.strip())
    if not new:
        raise BadLog("no events on stdin")
    if not dry:
        os.makedirs(os.path.dirname(os.path.abspath(path)), mode=0o700, exist_ok=True)
        fd = os.open(path, os.O_RDWR | os.O_CREAT | os.O_APPEND, 0o600)
    else:
        fd = os.open(path if os.path.exists(path) else os.devnull, os.O_RDONLY)
    with os.fdopen(fd, "r" if dry else "a+", encoding="utf-8") as f:
        fcntl.flock(f, fcntl.LOCK_SH if dry else fcntl.LOCK_EX)
        f.seek(0)
        old = f.read()
        if old and not old.endswith("\n"):
            new = "\n" + new
        load((old + new).split("\n"))
        if not dry:
            f.write(new)
            f.flush()
            os.fsync(f.fileno())
except (BadLog, OSError) as x:
    sys.exit(f"life_log_append: {x}\nNothing was written. Next: fix the input, then rerun.")
print(f"life_log_append: {'would add' if dry else 'added'} {len(new.strip().splitlines())} events", file=sys.stderr)
