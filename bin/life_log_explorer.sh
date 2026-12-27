#!/bin/bash
# LifeLogExplorer: LifeLog の木を、この PC のブラウザーで見る。判断待ちに「はい・いいえ」で答え、候補を足す。
# 画面で判断したことは、<person> の判断として <life_log.jsonl> に書き足す。書き換えも削除もしない。画面は 5 秒ごとに読み直す。
# この PC の中(127.0.0.1)だけで動く。もう動いていれば、画面を開くだけ。背後で動き続け、止め方は最後に表示する。
# <open_command> は、URL を 1 つ受け取って開くコマンド。NONE なら URL を表示するだけ。
set -euo pipefail
B="$(basename "$0")"; D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
usage() {
  { echo "$B: $1"; echo "usage: $B <life_log.jsonl> <person> <port> <open_command|NONE>"; echo "example: $B ~/_life_log/life_log.jsonl 太郎 8951 NONE"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
}
[ "$#" -eq 4 ] || usage "Wrong number of arguments"
[ -n "$2" ] && [ "$2" != AI ] || usage "person must be the name of the human who judges"
[[ "$3" =~ ^[1-9][0-9]{3,4}$ ]] || usage "Not a port: $3"
[ "$4" = NONE ] || [ -x "$4" ] || command -v "$4" >/dev/null || usage "Not a command: $4"
log="$(readlink -m "$1")"; url="http://127.0.0.1:$3/"
echo "$B: read and add to $log, judged by $2, at $url (this PC only)" >&2
who() { curl -s -m 2 "${url}api/who" 2>/dev/null || true; }
mine="$(python3 -I -c 'import json,sys; print(json.dumps({"log":sys.argv[1],"person":sys.argv[2]},ensure_ascii=False))' "$log" "$2")"
if [ "$(who)" != "$mine" ]; then
  messages="$(mktemp)"
  setsid python3 -I "$D/life_log_explorer.py" "$log" "$2" "$3" >"$messages" 2>&1 < /dev/null &
  for _ in $(seq 40); do [ "$(who)" = "$mine" ] && break; sleep 0.1; done
  [ "$(who)" = "$mine" ] || { echo "$B: could not start. Next: use another port, or stop what uses port $3" >&2; tail -3 "$messages" >&2; rm -f "$messages"; exit 1; }
  rm -f "$messages"
fi
[ "$4" = NONE ] || "$4" "$url"
echo "$B: to stop it: pkill -f 'life_log_explorer.py .* $3\$'" >&2
echo "Next: look at $url in the browser" >&2
