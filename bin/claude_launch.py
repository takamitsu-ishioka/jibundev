"""Implementation for claude_launch.sh; do not run directly.

  today <dir>   print the session ID of today's (local date) session whose
                recorded cwd is <dir>, newest first; print nothing if none
  resolve <arg> print the session ID for an exact session ID, or for a title
                regex that matches exactly one session
"""

import json
import os
import re
import sys
from datetime import datetime
from glob import glob

PROJECTS_DIR = os.path.expanduser("~/.claude/projects")


def fail(message):
    print(f"claude_launch: {message}", file=sys.stderr)
    raise SystemExit(1)


def iter_sessions():
    """Top-level sessions (subagents excluded), newest first, with the cwd
    recorded inside the log (not guessed from the folder name)."""
    sessions = []
    for path in glob(os.path.join(PROJECTS_DIR, "**", "*.jsonl"), recursive=True):
        if f"{os.sep}subagents{os.sep}" in path:
            continue
        ai_title = custom_title = ""
        cwd = None
        try:
            with open(path, encoding="utf-8") as f:
                for line in f:
                    try:
                        obj = json.loads(line)
                    except json.JSONDecodeError:
                        continue
                    if cwd is None and obj.get("cwd"):
                        cwd = obj["cwd"]
                    if obj.get("type") == "ai-title":
                        ai_title = obj.get("aiTitle", "")
                    elif obj.get("type") == "custom-title":
                        custom_title = obj.get("customTitle", "")
        except OSError:
            continue
        sessions.append({
            "session_id": os.path.splitext(os.path.basename(path))[0],
            "mtime": os.path.getmtime(path),
            "title": custom_title or ai_title,
            "cwd": cwd,
        })
    sessions.sort(key=lambda s: s["mtime"], reverse=True)
    return sessions


def today(target_dir):
    target_dir = os.path.abspath(target_dir)
    day = datetime.now().date()
    found = [s for s in iter_sessions()
             if s["cwd"] == target_dir and datetime.fromtimestamp(s["mtime"]).date() == day]
    if not found:
        return
    if len(found) > 1:
        print(f"claude_launch: {len(found)} sessions today in {target_dir}; "
              f"resuming the newest ({found[0]['session_id']})", file=sys.stderr)
    print(found[0]["session_id"])


def resolve(arg):
    sessions = iter_sessions()
    for s in sessions:
        if s["session_id"] == arg:
            print(arg)
            return
    try:
        regex = re.compile(arg)
    except re.error as e:
        fail(f"'{arg}' is neither a session ID nor a valid title regex ({e})")
    found = [s for s in sessions if s["title"] and regex.search(s["title"])]
    if not found:
        fail(f"no session matches: {arg}")
    if len(found) > 1:
        listing = "\n".join(f"  {s['session_id']}  {s['title']}" for s in found)
        fail(f"{len(found)} sessions match, narrow it down:\n{listing}")
    print(found[0]["session_id"])


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in ("today", "resolve"):
        fail("internal: expected 'today <dir>' or 'resolve <arg>'")
    if sys.argv[1] == "today":
        today(sys.argv[2])
    else:
        resolve(sys.argv[2])


if __name__ == "__main__":
    main()
