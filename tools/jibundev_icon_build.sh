#!/bin/bash
# PNG の画像(stdin)を、Windows のアイコン(.ico、16〜256 px の 7 サイズ入り)にして stdout へ出す。
# 正方形でなければ、長い辺に合わせて透明な余白を足して中央に置く(切り抜かない)。
# 出力は windows/JibunDev.ico に置く。インストーラーがショートカットの絵に使う。
set -euo pipefail

BASENAME="$(basename "$0")"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME < image.png > JibunDev.ico"
    echo "example: $BASENAME < ~/Downloads/jibundev.png > windows/JibunDev.ico"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

if [ "$#" -ne 0 ]; then
  usage "Too many arguments"
  exit 1
fi
if [ -t 0 ]; then
  usage "No input on stdin"
  exit 1
fi

if python3 -I "$SCRIPT_DIR/jibundev_icon_build.py"; then
  echo "$BASENAME: Next: git add windows/JibunDev.ico して commit し、JibunDev_install.cmd を実行し直すとデスクトップの絵が変わります" >&2
else
  echo "$BASENAME: Next: 入力が PNG か、Pillow が入っているか(python3 -c 'import PIL')を確かめてください" >&2
  exit 1
fi
