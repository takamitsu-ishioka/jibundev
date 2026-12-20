#!/usr/bin/env bash
# 利用者の憲法（<constitution_dir>/_mine/）を作り、Claude Code にそちらを読ませる。何度実行しても同じ状態になる（今ある一覧は変えない）。
# 作者の憲法（constitution/ の中のファイル）は作者の更新だけが書き、利用者は _mine/constitution.tsv だけを直す。_mine/ は git の管理外なので、更新とぶつからない。
# 作者のファイルをもう直接書き換えていたら、その中身を _mine/ に移してから、作者のファイルを作者の版に戻す。
# _mine/ の中身: constitution.sexpr = 利用者の正本、constitution.tsv = 利用者の一覧（直すのはこちら。constitution_mine_build.sh で正本に入る）、base.tsv = 最後に取り込んだ作者の一覧、accept.jsonl = 利用者の署名、
#   conflicts.json = 作者と利用者の両方が変えて、まだ選んでいない行、CLAUDE.md と constitution.wm.jsonl = 一覧から作るもの
set -euo pipefail
BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [ "$#" -ne 2 ] || [ ! -f "$1/constitution.tsv" ] || [ ! -f "$2" ]; then
  { echo "$BASENAME: Needs the constitution directory and an existing CLAUDE.md that loads it"
    echo "usage: $BASENAME <constitution_dir> <user_claude_md>"
    echo "example: $BASENAME ~/jibundev/constitution ~/.claude/CLAUDE.md"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
C="$(cd "$1" && pwd)"; MD="$2"; M="$C/_mine"
{ echo "input : $C/constitution.tsv (the author's list)"
  echo "output: $M/ (your list), and the line in $MD that loads the constitution"; } >&2
# 作者の版 = 上流と分かれたところ。利用者が書き換えを commit していても、作者の文を基準にする。上流が無ければ HEAD
AUTHOR="$(git -C "$C" merge-base HEAD '@{u}' 2>/dev/null || echo HEAD)"
if [ ! -f "$M/constitution.tsv" ]; then
  N="$C/_mine.new"; rm -rf -- "$N"; mkdir "$N"
  cp "$C/constitution.tsv" "$N/constitution.tsv"
  # 一覧ではなく正本の方を書き換えていたら、そちらの中身を移す
  if git -C "$C" diff --quiet "$AUTHOR" -- constitution.tsv 2>/dev/null && ! git -C "$C" diff --quiet "$AUTHOR" -- constitution.sexpr 2>/dev/null; then
    "$SCRIPT_DIR/constitution_source_export.sh" tsv < "$C/constitution.sexpr" > "$N/constitution.tsv" || { echo "$BASENAME: nothing was changed. Next: fix $C/constitution.sexpr" >&2; rm -r -- "$N"; exit 1; }
  fi
  git -C "$C" show "$AUTHOR:./constitution.tsv" > "$N/base.tsv" 2>/dev/null || cp "$C/constitution.tsv" "$N/base.tsv"
  : > "$N/accept.jsonl"; echo '{}' > "$N/conflicts.json"
  "$SCRIPT_DIR/constitution_mine_build.sh" "$C" "$N" || { echo "$BASENAME: your list is broken; nothing was changed. Next: fix $C/constitution.tsv" >&2; rm -r -- "$N"; exit 1; }
  if ! cmp -s "$N/CLAUDE.md" "$C/CLAUDE.md"; then
    cp "$C/CLAUDE.md" "$N/CLAUDE.md.edited"
    echo "$BASENAME: CLAUDE.md had text that is not in the list. It is kept in $M/CLAUDE.md.edited. Next: put it into $M/constitution.tsv" >&2
  fi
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
echo "$BASENAME: OK. Next: edit $M/constitution.tsv, then constitution_mine_build.sh $C $M" >&2
