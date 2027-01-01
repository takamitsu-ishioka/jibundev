#!/usr/bin/env bash
# 利用者の憲法（<constitution_dir>/_mine/）を作り、Claude Code にそちらを読ませる。何度実行しても同じ状態になる（今ある利用者の憲法は変えない）。
# 作者の憲法（constitution/ の中のファイル）は作者の更新だけが書き、利用者は自分の正本 _mine/constitution.sexpr だけを直す（constitution_edit.sh）。_mine/ は git の管理外なので、更新とぶつからない。
# 作者の正本をもう直接書き換えていたら、その中身を _mine/ に移してから、作者のファイルを作者の版に戻す。
# 作者の一覧や CLAUDE.md の方を書き換えていたら、正本には入れず、_mine/constitution.tsv.edited・_mine/CLAUDE.md.edited に残して知らせる（正本から作るものなので）。
# _mine/ の中身: constitution.sexpr = 利用者の正本、base.tsv = 最後に取り込んだ作者の一覧、accept.jsonl = 利用者の署名、
#   conflicts.json = 作者と利用者の両方が変えて、まだ選んでいない行、constitution.tsv・CLAUDE.md・constitution.wm.jsonl = 正本から作るもの
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 2 ] || [ ! -f "$1/constitution.sexpr" ] || [ ! -f "$2" ]; then
  { echo "$BASENAME: Needs the constitution directory and an existing CLAUDE.md that loads it"
    echo "usage: $BASENAME <constitution_dir> <user_claude_md>"
    echo "example: $BASENAME ~/jibundev/constitution ~/.claude/CLAUDE.md"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
C="$(cd "$1" && pwd)"; MD="$2"; M="$C/_mine"
{ echo "input : $C/constitution.sexpr (the author's constitution)"
  echo "output: $M/ (your constitution), and the line in $MD that loads the constitution"; } >&2
# 作者の版 = 上流と分かれたところ。利用者が書き換えを commit していても、作者の文を基準にする。上流が無ければ HEAD
AUTHOR="$(git -C "$C" merge-base HEAD '@{u}' 2>/dev/null || echo HEAD)"
if [ ! -f "$M/constitution.sexpr" ] && [ ! -f "$M/constitution.tsv" ]; then
  N="$C/_mine.new"; rm -rf -- "$N"; mkdir "$N"
  cp "$C/constitution.sexpr" "$N/constitution.sexpr"
  { git -C "$C" show "$AUTHOR:./constitution.sexpr" 2>/dev/null || cat "$C/constitution.sexpr"; } | "$SCRIPT_DIR/constitution_source_export.sh" tsv > "$N/base.tsv"
  : > "$N/accept.jsonl"; echo '{}' > "$N/conflicts.json"
  "$SCRIPT_DIR/constitution_mine_build.sh" "$C" "$N" || { echo "$BASENAME: the constitution is broken; nothing was changed. Next: fix $C/constitution.sexpr" >&2; rm -r -- "$N"; exit 1; }
  for f in constitution.tsv CLAUDE.md; do   # 正本とも、作者の版とも違う = 手で直した
    if ! cmp -s "$N/$f" "$C/$f" && ! git -C "$C" show "$AUTHOR:./$f" 2>/dev/null | cmp -s - "$C/$f"; then
      cp "$C/$f" "$N/$f.edited"
      echo "$BASENAME: $f had text that is not in constitution.sexpr. It is kept in $M/$f.edited, and is not used yet. Next: put it into $M/constitution.sexpr with constitution_edit.sh" >&2
    fi
  done
  mv "$N" "$M"
  # 中身は _mine/ に移したので、作者のファイルを戻す（更新が止まらないように）
  if git -C "$C" rev-parse HEAD >/dev/null 2>&1; then
    for f in constitution.sexpr constitution.tsv CLAUDE.md constitution.wm.jsonl; do
      ! git -C "$C" cat-file -e "$AUTHOR:./$f" 2>/dev/null || git -C "$C" checkout -q "$AUTHOR" -- "$f"
    done
  fi
fi
python3 -I - "$C" "$MD" "$HOME" <<'P'
import sys
c, md, home = sys.argv[1:]
s = open(md, encoding="utf-8").read(); L = s.split("\n")
new = f"@{c}/_mine/CLAUDE.md"
short = c.replace(home + "/", "~/", 1)
old = {f"@{c}/CLAUDE.md", f"@{short}/CLAUDE.md", f"@{short}/_mine/CLAUDE.md"}
at = [i for i, l in enumerate(L) if l.strip() == new or l.strip() in old]
if not at:
    sys.exit(f"constitution_mine_init: no line in {md} loads the constitution. Next: add this line: {new}")
out = [new if i == at[0] else l for i, l in enumerate(L) if i == at[0] or i not in at]
if out != L:
    open(md, "w", encoding="utf-8").write("\n".join(out))
P
echo "$BASENAME: OK. Next: change $M/constitution.sexpr with constitution_edit.sh" >&2
