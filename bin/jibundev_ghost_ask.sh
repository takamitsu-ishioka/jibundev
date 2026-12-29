#!/bin/bash
# あなたの分身（Ghost）に質問する。Ghost は <target_dir> のファイルを読み、あなたの憲法に沿って答える。読むだけで、ファイルは変えない。
# 質問は stdin、答えは stdout。LLint が答えを憲法と照らし、食い違いがあれば stderr に「[llint] 」で始まる行を出す。
# 聞く前に毎回、今の憲法（利用者の憲法 _mine/ があればそちら）の写しを LLint に発行させる。写しは ~/.ghost_constitution に置く。
#   認めていない行があれば、写しは発行されず、答えない。先に constitution_review.sh で認める。
# あなたが Ghost に教えた答え（~/_taught/taught.jsonl、あれば）も、写しの横に taught.md として置いて読ませる。憲法と食い違えば憲法を採る。
# <target_dir> の中身は AI の会社（Anthropic）に送られる。Claude の利用枠も使う（質問 1 回につき、答えるモデルと、照らすモデル 2 つ）。
# 会話は 1 本で、前の質問を憶えている（~/.ghost_ask）。ほかの人や、ほかの PC からは使えない。LAN には何も公開しない。
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 2 ] || [ ! -d "$1" ] || [ -t 0 ]; then
  { echo "$BASENAME: Needs an existing folder, a model, and a question on stdin"
    echo "usage: echo \"<question>\" | $BASENAME <target_dir> <model>"
    echo "example: echo 'このフォルダーは何のためのものですか？' | $BASENAME ~/work sonnet"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"; HOMES="$(dirname "$REPO")"
C="$REPO/constitution"; LL="$HOMES/llint/bin"; GHOST="$HOMES/ghost/bin/ghost_ask.sh"; COPY="$HOME/.ghost_constitution"
for f in "$LL/llint_cache_issue.sh" "$GHOST"; do
  [ -x "$f" ] || { echo "$BASENAME: not installed: $f" >&2; echo "Next: make -C $REPO build" >&2; exit 1; }
done
W="$(mktemp -d)"; trap 'rm -r -- "$W"' EXIT
D="$C"; cat "$C/constitution.accept.jsonl" > "$W/accept"
if [ -f "$C/_mine/constitution.tsv" ]; then D="$C/_mine"; cat "$D/accept.jsonl" >> "$W/accept"; fi
mkdir -p "$COPY"
if ! "$LL/llint_cache_issue.sh" "$D/CLAUDE.md" "$D/constitution.wm.jsonl" "$W/accept" /dev/null sonnet opus "$COPY" 2> "$W/err"; then
  cat "$W/err" >&2
  echo "$BASENAME: your constitution is not accepted line by line; no answer is given. Next: $C/constitution_check.sh $C text" >&2
  exit 1
fi
TAUGHT="$HOME/_taught/taught.jsonl"; PRINT="$HOMES/ghost/bin/ghost_taught_print.sh"
if [ -f "$TAUGHT" ] && [ -x "$PRINT" ]; then
  "$PRINT" < "$TAUGHT" > "$W/taught.md"
  cmp -s "$W/taught.md" "$COPY/taught.md" || cp "$W/taught.md" "$COPY/taught.md"  # 変わったときだけ書く（Ghost は更新の時刻を見る）
else rm -f "$COPY/taught.md"; fi
rc=0; "$GHOST" "$(id -un)" "$(cd "$1" && pwd)" "$2" "$COPY" || rc=$?
exit "$rc"
