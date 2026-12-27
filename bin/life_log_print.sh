#!/bin/bash
# LifeLog(JSON Lines, stdin)を、探索の木として stdout に出す。
# 生きることは探索すること。通った道は木になり、末端は「未探索の候補」か「棄却された候補」になる。
# バックトラックとは前提破壊のことである。だから「戻る」という出来事は無く、「前提を壊す」だけがある。
# 遷移(採用・棄却・完了・再開)の提案は AI、判断はヒト。AI が書いてよいのは add と propose だけ。
# ただし、ヒトが任せた範囲(自律探索モード)では AI が判断してよい。そのときは "by":"AI","entrusted_by":"<任せたヒト>" と書く。
#   tree  : 木の全体。捨てた枝も、理由ごと出す
#   leaves: 末端だけ。遷移の提案(判断待ち。末端でなくても出す)、まだ行ける所(未探索)、次の候補がまだ書かれていない所、棄却した所の順
#   json  : 画面やほかのプログラムのための形。空の記録なら []
# 書き足すのは life_log_append.sh、画面で見て判断するのは life_log_explorer.sh。
# 1 行 1 イベント。追記だけで、書き換えない。
#   {"ts":"...","op":"add","id":"...","parent":"<id>|null","title":"...","premises":["..."],"note":"...","link":"..."}
#   {"ts":"...","op":"status","id":"...","status":"open|chosen|abandoned|done","by":"<判断したヒト>","reason":"..."}
#   {"ts":"...","op":"propose","ids":["..."],"to":"open|chosen|abandoned|done","premise":"(棄却のときだけ)","reason":"..."}
#   {"ts":"...","op":"break","premise":"...","ids":["..."],"by":"<判断したヒト>","reason":"..."}
#   {"ts":"...","op":"undo","event":<何番目の出来事か。1 から数え、空行は数えない>,"by":"<判断したヒト>","reason":"..."}
# undo は、その出来事を無かったことにする。行は消さないので、取り消したことも残る。取り消しの取り消しは無い。
# premises は、その候補が乗っている前提(無くてもよい)。propose は提案で、状態は変わらない。
# break はヒトの判断で、ids の候補だけを棄却する。同じ前提に乗るほかの候補は、棄却の提案になる。
# 提案への答えは status か break で書く。断るときは、今の状態をもう一度書く。
# 前提の多くは、壊れて初めて見える。add のときに書いていなければ、propose か break が書き足す。
# 同じ前提かどうかは、文字が完全に同じかで決める。survival-strategy の exploration_log.jsonl も、そのまま読める。
set -euo pipefail
B="$(basename "$0")"; D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
usage() {
  { echo "$B: $1"; echo "usage: $B <tree|leaves|json> < life_log.jsonl"; echo "example: $B tree < ~/_life_log/life_log.jsonl"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
}
[ "$#" -eq 1 ] || usage "Wrong number of arguments"
case "$1" in tree|leaves|json) ;; *) usage "Unknown format: $1" ;; esac
[ ! -t 0 ] || usage "stdin is required"
exec python3 -I "$D/life_log_print.py" "$1"
