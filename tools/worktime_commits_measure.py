"""Estimate a lower bound of working time from git commit timestamps.

stdin: one target per line, "REPO_DIR" or "REPO_DIR:PATH" (PATH limits to that subtree).
Commits closer than GAP minutes are one working block. Each block also gets
GAP_PAD minutes for the work before its first commit (a fixed, stated guess).
"""
import datetime as dt
import json
import subprocess
import sys

PAD_MINUTES = 10


def commit_times(target):
    repo, _, path = target.partition(":")
    cmd = ["git", "-C", repo, "log", "--format=%aI"] + (["--", path] if path else [])
    out = subprocess.run(cmd, capture_output=True, text=True, check=True).stdout.split()
    return [dt.datetime.fromisoformat(x) for x in out]


def blocks(times, gap):
    result = []
    for t in sorted(times):
        if result and t - result[-1][1] <= gap:
            result[-1][1] = t
        else:
            result.append([t, t])
    return result


def main():
    gap_minutes, fmt = int(sys.argv[1]), sys.argv[2]
    targets = [line.strip() for line in sys.stdin if line.strip()]
    times = []
    for target in targets:
        found = commit_times(target)
        print(f"{target}: {len(found)} commits", file=sys.stderr)
        times += found
    if not times:
        raise SystemExit("no commits found")
    pad = dt.timedelta(minutes=PAD_MINUTES)
    bs = blocks(times, dt.timedelta(minutes=gap_minutes))
    hours = sum(((b - a) + pad for a, b in bs), dt.timedelta()).total_seconds() / 3600
    row = {
        "commits": len(times),
        "first": min(times).isoformat(timespec="minutes"),
        "last": max(times).isoformat(timespec="minutes"),
        "elapsed_days": round((max(times) - min(times)).total_seconds() / 86400, 1),
        "active_days": len({t.date() for t in times}),
        "blocks": len(bs),
        "gap_minutes": gap_minutes,
        "pad_minutes": PAD_MINUTES,
        "active_hours_lower": round(hours, 1),
    }
    if fmt == "json":
        print(json.dumps(row, ensure_ascii=False))
    else:
        print("\t".join(row))
        print("\t".join(str(v) for v in row.values()))


if __name__ == "__main__":
    main()
