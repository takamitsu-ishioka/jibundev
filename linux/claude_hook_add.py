# claude_hook_add.sh から呼ぶ。説明はそちらに書く。
import json, os, shutil, sys

path, event, timeout, command = os.path.realpath(sys.argv[1]), sys.argv[2], int(sys.argv[3]), sys.argv[4]
fail = lambda why: sys.exit(f"claude_hook_add: {why}; nothing was changed. Next: fix {path}")
d = {}
if os.path.exists(path):
    try:
        with open(path, encoding="utf-8") as f:
            text = f.read()
        d = json.loads(text) if text.strip() else {}
    except ValueError as ex:
        fail(f"not valid JSON ({ex})")
if not isinstance(d, dict) or not isinstance(d.get("hooks", {}), dict) or not isinstance(d.get("hooks", {}).get(event, []), list):
    fail("the settings have an unexpected shape")
groups = d.setdefault("hooks", {}).setdefault(event, [])
if any(h.get("command") == command for g in groups if isinstance(g, dict) for h in g.get("hooks", []) if isinstance(h, dict)):
    print("claude_hook_add: already there. Next: nothing to do", file=sys.stderr)
    sys.exit(0)
groups.append({"hooks": [{"type": "command", "timeout": timeout, "command": command}]})
keep = path + ".before_jibundev"
if os.path.exists(path) and not os.path.exists(keep):
    shutil.copy2(path, keep)
os.makedirs(os.path.dirname(path), exist_ok=True)
new = path + ".new_jibundev"
with open(new, "w", encoding="utf-8") as f:
    json.dump(d, f, ensure_ascii=False, indent=2)
    f.write("\n")
if os.path.exists(path):
    shutil.copymode(path, new)
os.replace(new, path)   # 途中で止まっても、設定が壊れない
print("claude_hook_add: added. Next: start a new conversation in Claude Code", file=sys.stderr)
