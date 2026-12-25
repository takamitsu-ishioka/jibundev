#!/bin/bash
# JibunDev の Linux（OS と道具）を更新する。JibunDev は Linux の自動更新を止めているので、Linux の更新はこの道具でだけ行う（Claude Code は自動で更新される）。
# 更新は仕組みを複雑にし、つなぎ目（段差）を増やす。不具合はつなぎ目に湧く。だから更新するかはヒトが決める。
# 引数の check は、更新できるものの一覧を出すだけ（パッケージの一覧の取り直しだけは行う）。
# apply は、一覧を見せてから更新する。apply と打つこと（AI なら許可を得て動かすこと）がヒトの判断になる。
# --confirm を付けると、更新の直前に端末で y/N を聞く。
# 更新のあとで、Windows のプログラムを動かすための登録（WSLInterop）を確かめ、消えていたら足し直す。
# 終了コード: 0 正常、1 引数の誤り・失敗、3 取りやめた
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <check|apply> [--confirm]"
    echo "example: $BASENAME check"
    echo "example: $BASENAME apply --confirm"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

CONFIRM=false
ARGS=()
for a in "$@"; do
  case "$a" in
    --confirm) CONFIRM=true ;;
    --*) usage "Unknown option: $a"; exit 1 ;;
    *) ARGS+=("$a") ;;
  esac
done
[ "${#ARGS[@]}" -eq 1 ] || { usage "Wrong number of arguments"; exit 1; }
MODE="${ARGS[0]}"
case "$MODE" in check|apply) ;; *) usage "Unknown mode: $MODE"; exit 1 ;; esac

log() { echo "$(date '+%F %T') $*" >&2; }

{
  echo "$BASENAME: target: this JibunDev environment's packages (apt)"
  echo "$BASENAME: mode:   $MODE$($CONFIRM && echo ' (--confirm: asks before upgrading)')"
  [ "$MODE" = check ] && echo "$BASENAME: (check: nothing will be upgraded)"
} >&2

log "refreshing the package lists (sudo apt-get update)"
sudo apt-get update -qq

list="$(apt list --upgradable 2>/dev/null | grep -v '^Listing' || true)"
if [ -z "$list" ]; then
  log "nothing to upgrade"
  echo "$BASENAME: done. Next: nothing to do." >&2
  exit 0
fi
count="$(printf '%s\n' "$list" | wc -l)"
printf '%s\n' "$list"
log "$count package(s) can be upgraded"
if printf '%s\n' "$list" | grep -q '^systemd/'; then
  echo "$BASENAME: note: systemd is included. Its upgrade has wiped WSLInterop before; it will be checked afterwards." >&2
fi

if [ "$MODE" = check ]; then
  echo "$BASENAME: done. Next: to upgrade, run: $BASENAME apply" >&2
  exit 0
fi

if $CONFIRM; then
  printf '%s' "Upgrade these $count package(s)? [y/N] " >&2
  read -r answer </dev/tty || answer=""
  case "$answer" in
    y|Y|yes) ;;
    *) echo "$BASENAME: canceled. Nothing was upgraded." >&2; exit 3 ;;
  esac
fi

log "upgrading (sudo apt-get upgrade)"
# 途中で設定ファイルの扱いを聞かれても止まらないよう、今の設定を残す側を選ぶ
sudo DEBIAN_FRONTEND=noninteractive apt-get -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold upgrade -y -qq
log "upgrade finished"

log "checking WSLInterop"
if "$SCRIPT_DIR/wsl_interop_fix.sh" apply; then
  echo "$BASENAME: done. Next: run 'make -C ~/jibundev check' to confirm the environment." >&2
else
  echo "$BASENAME: upgraded, but Windows programs do not run from WSL. Next: see the message above." >&2
  exit 1
fi
