"""Implementation for claude_session_to_markdown.sh; do not run directly."""

import json
import os
import re
import sys
from datetime import datetime
from glob import glob

PROJECTS_DIR = os.path.expanduser("~/.claude/projects")
# Claude Code が会話に差し込む制御用の文字列（人が書いたものではない）
SYSTEM_TAGS = (
    "ide_selection|ide_opened_file|system-reminder|command-name|command-message|command-args"
    "|local-command-caveat|local-command-stdout|local-command-stderr|previous-conversation"
)
SYSTEM_TAG_PATTERN = re.compile(rf"<({SYSTEM_TAGS})[^>]*>.*?</\1>", re.DOTALL)


def fail(message):
    print(f"claude_session_to_markdown: {message}", file=sys.stderr)
    raise SystemExit(1)


def iter_sessions():
    """Top-level sessions (subagents excluded), newest first."""
    sessions = []
    for path in glob(os.path.join(PROJECTS_DIR, "**", "*.jsonl"), recursive=True):
        if f"{os.sep}subagents{os.sep}" in path:
            continue
        ai_title = custom_title = ""
        try:
            with open(path, encoding="utf-8") as f:
                for line in f:
                    try:
                        obj = json.loads(line)
                    except json.JSONDecodeError:
                        continue
                    if obj.get("type") == "ai-title":
                        ai_title = obj.get("aiTitle", "")
                    elif obj.get("type") == "custom-title":
                        custom_title = obj.get("customTitle", "")
        except OSError:
            continue
        sessions.append({
            "session_id": os.path.splitext(os.path.basename(path))[0],
            "path": path,
            "mtime": os.path.getmtime(path),
            "title": custom_title or ai_title,
        })
    sessions.sort(key=lambda s: s["mtime"], reverse=True)
    return sessions


def resolve_session(arg):
    sessions = iter_sessions()
    for s in sessions:
        if s["session_id"] == arg:
            return s
    try:
        regex = re.compile(arg)
    except re.error as e:
        fail(f"'{arg}' is neither a session ID nor a valid title regex ({e})")
    found = [s for s in sessions if s["title"] and regex.search(s["title"])]
    if not found:
        fail(f"no session matches: {arg}. Next: run 'list' to see session IDs and titles")
    if len(found) > 1:
        listing = "\n".join(f"  {s['session_id']}  {s['title']}" for s in found)
        fail(f"{len(found)} sessions match, narrow it down:\n{listing}")
    return found[0]


def text_of(content, strip_system_tags):
    if isinstance(content, str):
        content = [{"type": "text", "text": content}]
    parts = []
    for block in content:
        if block.get("type") != "text":
            continue
        text = block.get("text", "")
        if strip_system_tags:
            text = SYSTEM_TAG_PATTERN.sub("", text)
        text = text.strip()
        if text:
            parts.append(text)
    return "\n\n".join(parts)


def to_markdown(path):
    out = []
    with open(path, encoding="utf-8") as f:
        for line in f:
            try:
                obj = json.loads(line)
            except json.JSONDecodeError:
                continue  # an active session may end with an incomplete line
            if obj.get("isSidechain") or obj.get("type") not in ("user", "assistant"):
                continue
            role = obj["type"]
            text = text_of(obj.get("message", {}).get("content", []), role == "user")
            if not text:
                continue
            heading = "## 私：" if role == "user" else "## Claude:"
            if obj.get("timestamp"):
                stamp = datetime.fromisoformat(obj["timestamp"].replace("Z", "+00:00"))
                heading += " " + stamp.astimezone().strftime("%Y-%m-%d %H:%M:%S")
            out.append(f"{heading}\n{text}")
    return "\n\n".join(out) + "\n"


def main():
    if len(sys.argv) != 2:
        fail("internal: expected exactly one argument")
    if sys.argv[1] == "list":
        sessions = iter_sessions()
        width = max((len(s["session_id"]) for s in sessions), default=36)
        print(f"{'SESSION ID':<{width}}  UPDATED           TITLE")
        for s in sessions:
            updated = datetime.fromtimestamp(s["mtime"]).strftime("%Y-%m-%d %H:%M")
            print(f"{s['session_id']:<{width}}  {updated}  {s['title']}")
        return
    sys.stdout.write(to_markdown(resolve_session(sys.argv[1])["path"]))
    print("claude_session_to_markdown: Next: the output contains personal information; "
          "save it under a folder whose name starts with _ (not in git history)", file=sys.stderr)


if __name__ == "__main__":
    try:
        main()
    except BrokenPipeError:
        # the reader (e.g. `| head`) stopped early; not an error
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())
        sys.exit(0)
    finally:
        try:
            sys.stdout.close()
        except BrokenPipeError:
            pass
