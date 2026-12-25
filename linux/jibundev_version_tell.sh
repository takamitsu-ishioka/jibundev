#!/bin/bash
# 直前の更新で JibunDev がどの版からどの版になったかを、1 行で stdout に出す。Claude Code の SessionStart フック向け（stdout は Claude に渡る）。
# 「何が新しくなった？」に、範囲を推測せずに答えるため。前の版は、git が更新（reset）のときに残す ORIG_HEAD を読む。別の記録は持たない。
# 更新したことが無い・分からないときは、何も出さない。会話を止めないよう、いつも 0 で終わる（引数の誤りだけ 2）。
set -uo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
  { echo "$BASENAME: Needs the JibunDev directory"
    echo "usage: $BASENAME <repo_dir>"
    echo "example: $BASENAME ~/jibundev"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
g() { git -C "$1" "${@:2}" 2>/dev/null; }
old="$(g "$1" rev-parse -q --verify --short 'ORIG_HEAD^{commit}')" || exit 0
new="$(g "$1" merge-base HEAD '@{u}')" && new="$(g "$1" rev-parse --short "$new")" || exit 0   # 利用者自身の commit は数えない
n="$(g "$1" rev-list --count "$old..$new")" || exit 0
[ "$n" -gt 0 ] || exit 0
echo "JibunDev は、直前の更新で $old から $new になった（変更 $n 件）。何が新しくなったかを聞かれたら、この範囲を見て答える: git -C $1 log --date=short --format='%ad %s' $old..$new"
