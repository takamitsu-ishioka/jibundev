#!/bin/bash
# git のリポジトリを、自分で直したファイルを失わずに、作者の最新版にする。
# 触っていないファイルは作者の新しい版にする。自分だけが直したファイルは、そのまま。
# 両方が直したファイルは、行が重ならなければ両方を合わせる。重なるか、合わせると文法が壊れるなら、自分の版を残す。
# 直したものは、先に <repo>/.git/before_update/<日時>/ に写しを取る。自分の commit は、枝 before_update_<日時> に残し、中身は「まだ commit していない変更」になる。
# stdout: TSV（merged = 合わせた、kept = 両方が直したので自分の版を残した、mine = 自分だけが直した、ファイル名）。
# exit code: 0 = 最新になった・もう最新（kept があっても 0）、1 = 更新しなかった（何も変えていない）、2 = 引数の誤り。
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 1 ] || ! git -C "$1" rev-parse --git-dir >/dev/null 2>&1; then
  { echo "$BASENAME: Needs a git repository"
    echo "usage: $BASENAME <repo_dir>"
    echo "example: $BASENAME ~/jibundev"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
exec python3 -I "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/git_repo_update.py" "$(git -C "$1" rev-parse --show-toplevel)"
