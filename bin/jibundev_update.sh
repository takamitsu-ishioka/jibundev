#!/bin/bash
# JibunDev を、自分で直したところを失わずに、最新版にする。JibunDev_install.cmd をもう一度動かしたときも、これが動く。
#   1. 作者の憲法のファイルを直接直していたら、自分用の憲法（constitution/_mine/）に移す（constitution_mine_init.sh）
#   2. 作者の最新版を取り込む。直した道具や文書は残す（git_repo_update.sh）
#   3. make build（憲法の変更の取り込み、LLint・Ghost・PLATON の更新を含む）
# 取り込めないときは、今の版のまま 3 を行い、そのことを知らせる。Linux そのものの更新は jibundev_system_update.sh。
set -euo pipefail
BASENAME="$(basename "$0")"
if [ "$#" -ne 1 ] || [ ! -f "$1/constitution/constitution.tsv" ]; then
  { echo "$BASENAME: Needs the JibunDev directory"
    echo "usage: $BASENAME <repo_dir>"
    echo "example: $BASENAME ~/jibundev"
    echo; awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"; } >&2
  exit 2
fi
main() {   # 途中でこのファイル自身が新しくなるので、先に全部を読み込ませる
  local repo md="$HOME/.claude/CLAUDE.md" changed
  repo="$(cd "$1" && pwd)"
  { echo "input : the author's newest version (GitHub)"; echo "output: $repo, then make build"; } >&2
  # 作者の版（上流と分かれたところ）と比べるので、commit した書き換えも見つかる
  changed="$(git -C "$repo" diff --name-only "$(git -C "$repo" merge-base HEAD '@{u}' 2>/dev/null || echo HEAD)" -- constitution/constitution.sexpr constitution/constitution.tsv constitution/CLAUDE.md constitution/constitution.wm.jsonl)"
  if [ -n "$changed" ] && [ ! -f "$repo/constitution/_mine/constitution.tsv" ] && [ -f "$md" ]; then
    "$repo/constitution/constitution_mine_init.sh" "$repo/constitution" "$md" || echo "$BASENAME: your constitution could not be moved to _mine/" >&2
  fi
  "$repo/bin/git_repo_update.sh" "$repo" >&2 || echo "$BASENAME: could not take in the newest version; going on with the one you have" >&2
  make -C "$repo" build
  exit $?
}
main "$@"
