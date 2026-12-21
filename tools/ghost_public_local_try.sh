#!/bin/bash
# 公開用の Ghost を、この PC の中だけで試す。インターネットには何も開かない（127.0.0.1 でだけ受ける）。
# 組み合わせるもの（どれも別のリポジトリの部品のまま）:
#   1. 資料を集める: tools/ghost_material_build.sh → <ghost_dir>/_try_material（毎回作り直す）
#   2. ページを出す: このリポジトリを http://localhost:<web_port>/ で配る（python3 -m http.server）
#   3. 入口: <platon_dir>/scripts/platon_web_serve.sh を 127.0.0.1:<api_port> で起こす（1 人 10 問・全体 30 問）
#   4. 答える部品: <ghost_dir>/bin/ghost_public_answer.sh（憲法は ~/.ghost_constitution、モデルは claude-sonnet-5-5）
#      問答は <ghost_dir>/_try_conversations/ に残る（試験の記録。消さない）
# API の鍵は <ghost_dir>/.env の ANTHROPIC_API_KEY（ヒトが書く）。質問 1 件ごとに、Claude Console のクレジットを使う。
# 残高が尽きたら ~/bin/ntfy/ntfy_notification_send.sh で知らせる。Ctrl+C で全部止まる。
set -euo pipefail

BASENAME="$(basename "$0")"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <ghost_dir> <platon_dir> <web_port> <api_port> <note_articles_dir>"
    echo "example: $BASENAME ~/ghost ~/projects/platon 18786 18787 ~/note-article-manager/articles"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 5 ]; then
  usage "Wrong number of arguments"
  exit 1
fi
ghost_dir="$(cd "$1" && pwd)"; platon_dir="$(cd "$2" && pwd)"; web_port="$3"; api_port="$4"; notes_dir="$(cd "$5" && pwd)"
for n in "$web_port" "$api_port"; do
  case "$n" in ''|*[!0-9]*) usage "Not a port number: $n"; exit 1 ;; esac
done
answer="$ghost_dir/bin/ghost_public_answer.sh"
serve="$platon_dir/scripts/platon_web_serve.sh"
notify="$HOME/bin/ntfy/ntfy_notification_send.sh"
persona="$HOME/.ghost_constitution"
material="$ghost_dir/_try_material"
conversations="$ghost_dir/_try_conversations"
for x in "$answer" "$serve" "$notify"; do
  [ -x "$x" ] || { echo "$BASENAME: not executable: $x" >&2; echo "Next: check the repositories are cloned and up to date" >&2; exit 1; }
done
if [ ! -r "$ghost_dir/.env" ]; then
  echo "$BASENAME: no $ghost_dir/.env" >&2
  echo "Next: cp $ghost_dir/.env.template $ghost_dir/.env and write ANTHROPIC_API_KEY (a human does this)" >&2
  exit 1
fi

{
  echo "== $BASENAME"
  echo "  page    : http://localhost:$web_port/ghost.html?api=http://127.0.0.1:$api_port"
  echo "  entrance: 127.0.0.1:$api_port (10/ip/day, 30/day)"
  echo "  answer  : $answer (claude-sonnet-5-5, constitution $persona)"
  echo "  material: $material (rebuilt now from $REPO_DIR)"
  echo "  record  : $conversations (questions and answers, kept)"
  echo "  notify  : $notify (only when the credit runs out)"
} >&2

mkdir -p "$conversations"
rm -rf "$material"
"$REPO_DIR/tools/ghost_material_build.sh" "$notes_dir" "$material"

pids=()
cleanup() { kill "${pids[@]}" 2>/dev/null || true; wait 2>/dev/null || true; echo "$BASENAME: stopped" >&2; }
trap cleanup EXIT INT TERM

python3 -m http.server "$web_port" --bind 127.0.0.1 --directory "$REPO_DIR" >/dev/null 2>&1 &
pids+=($!)
"$serve" "$api_port" "http://localhost:$web_port" 10 30 "$notify" "$answer" "$persona" "$material" claude-sonnet-5-5 "$conversations" &
pids+=($!)
sleep 1
echo "$BASENAME: Next: open http://localhost:$web_port/ghost.html?api=http://127.0.0.1:$api_port in the browser. Ctrl+C to stop." >&2
wait
