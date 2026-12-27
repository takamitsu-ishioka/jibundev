#!/bin/bash
# LifeLog に出来事を書き足す。出来事は stdin から、JSON Lines で受け取る(形式は life_log_print.sh を参照)。ts が無ければ、今の時刻を入れる。
# 書き足した後の記録が正しく読めることを確かめてから、全部をまとめて書く。1 つでも誤りがあれば、何も書かない。
# 記録のファイルが無ければ作る(本人だけが読める)。同時に書いても混ざらない。--dry-run は、確かめるだけで書かない。
# 遷移(採用・棄却・完了・再開)の提案は AI、判断はヒト。AI は add と propose を書く。status と break は、ヒトが判断を言った後に、by にその人の名前を書く。
set -euo pipefail
B="$(basename "$0")"; D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
usage() {
  { echo "$B: $1"; echo "usage: $B <life_log.jsonl> [--dry-run] < events.jsonl"
    echo "example: echo '{\"op\":\"add\",\"id\":\"walk\",\"parent\":null,\"title\":\"朝、散歩する\"}' | $B ~/_life_log/life_log.jsonl"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
}
[ "$#" -eq 1 ] || { [ "$#" -eq 2 ] && [ "$2" = --dry-run ]; } || usage "Wrong arguments"
[ ! -t 0 ] || usage "stdin is required"
echo "$B: write $1${2:+ (dry run: nothing is written)}" >&2
exec python3 -I "$D/life_log_append.py" "$@"
