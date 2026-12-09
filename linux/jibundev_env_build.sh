#!/bin/bash
# JibunDev の Linux 側を構築する。何度実行しても同じ状態になる（冪等）。
#   1. 基本ツール（git, make, curl）を入れる（無ければ）
#   2. Claude Code を公式の方法で入れる（無ければ）
#   3. ~/.claude/CLAUDE.md から、このリポジトリの憲法を読み込ませる（@ による読み込み）
#   4. Windows のブラウザでログインできるようにする（BROWSER）
#   5. 作業用のフォルダー ~/work を作る
# 既存のファイルは消さない。~/.claude/CLAUDE.md に利用者が書いた行も残す。
set -euo pipefail

BASENAME="$(basename "$0")"
usage() {
  {
    echo "$BASENAME: $1"
    echo "usage: $BASENAME <repo_dir> [--dry-run]"
    echo "example: $BASENAME ~/jibundev"
    echo
    awk 'NR>1 && /^#/{sub(/^# ?/,""); print; next} NR>1{exit}' "$0"
  } >&2
}

DRY_RUN=false
ARGS=()
for a in "$@"; do
  case "$a" in
    --dry-run) DRY_RUN=true ;;
    --*) usage "Unknown option: $a"; exit 1 ;;
    *) ARGS+=("$a") ;;
  esac
done
[ "${#ARGS[@]}" -eq 1 ] || { usage "Wrong number of arguments"; exit 1; }
REPO_DIR="$(cd "${ARGS[0]}" && pwd)"
CONSTITUTION="$REPO_DIR/constitution/CLAUDE.md"
[ -f "$CONSTITUTION" ] || { echo "$BASENAME: constitution not found: $CONSTITUTION" >&2; exit 1; }

CLAUDE_MD="$HOME/.claude/CLAUDE.md"
IMPORT_LINE="@$CONSTITUTION"
BROWSER_SCRIPT="$HOME/.local/bin/jibundev_browser_open.sh"
WORK_DIR="$HOME/work"
BASHRC="$HOME/.bashrc"
MARK_BEGIN="# >>> jibundev >>>"
MARK_END="# <<< jibundev <<<"

{
  echo "$BASENAME: repo:         $REPO_DIR"
  echo "$BASENAME: constitution: $CLAUDE_MD (adds: $IMPORT_LINE)"
  echo "$BASENAME: browser:      $BROWSER_SCRIPT"
  echo "$BASENAME: bashrc:       $BASHRC (block between jibundev markers)"
  echo "$BASENAME: work dir:     $WORK_DIR"
  $DRY_RUN && echo "$BASENAME: (dry-run: nothing will be changed)"
} >&2

log() { echo "$(date '+%F %T') $*" >&2; }
run() { if $DRY_RUN; then echo "  would run: $*" >&2; else "$@"; fi; }

# 1. 基本ツール
missing=()
for c in git make curl; do command -v "$c" >/dev/null || missing+=("$c"); done
if [ "${#missing[@]}" -gt 0 ]; then
  log "1/5 installing: ${missing[*]}"
  run sudo apt-get update -qq
  run sudo apt-get install -y -qq "${missing[@]}" ca-certificates
else
  log "1/5 basic tools: ok"
fi

# 2. Claude Code（公式のインストーラー。再配布はしない）
export PATH="$HOME/.local/bin:$PATH"
if command -v claude >/dev/null; then
  log "2/5 Claude Code: ok ($(claude --version 2>/dev/null | head -1))"
else
  log "2/5 installing Claude Code (official installer)"
  if $DRY_RUN; then echo "  would run: curl -fsSL https://claude.ai/install.sh | bash" >&2
  else curl -fsSL https://claude.ai/install.sh | bash; fi
fi

# 3. 憲法の読み込み
if [ -f "$CLAUDE_MD" ] && grep -qxF "$IMPORT_LINE" "$CLAUDE_MD"; then
  log "3/5 constitution: ok"
else
  log "3/5 adding the constitution to $CLAUDE_MD"
  if ! $DRY_RUN; then
    mkdir -p "$(dirname "$CLAUDE_MD")"
    if [ ! -f "$CLAUDE_MD" ]; then
      printf '# 自分用の規則はこの下に書いてください。JibunDev の憲法は次の行で読み込まれます。\n\n' > "$CLAUDE_MD"
    fi
    printf '%s\n' "$IMPORT_LINE" >> "$CLAUDE_MD"
  fi
fi

# 4. ブラウザ（Windows 側で開く）と PATH
if ! $DRY_RUN; then
  mkdir -p "$(dirname "$BROWSER_SCRIPT")"
  cat > "$BROWSER_SCRIPT" <<'S'
#!/bin/bash
# URL を Windows の既定のブラウザで開く（Claude Code のログイン用）
# explorer.exe は & や % を含む長い URL を URL と見なさず、「ドキュメント」フォルダーを開いてしまう
exec /mnt/c/Windows/System32/rundll32.exe url.dll,FileProtocolHandler "$1"
S
  chmod +x "$BROWSER_SCRIPT"
  touch "$BASHRC"
  if ! grep -qxF "$MARK_BEGIN" "$BASHRC"; then
    printf '\n%s\nexport PATH="$HOME/.local/bin:$PATH"\nexport BROWSER="%s"\n%s\n' \
      "$MARK_BEGIN" "$BROWSER_SCRIPT" "$MARK_END" >> "$BASHRC"
  fi
fi
log "4/5 browser and PATH: ok"

# 5. 作業用フォルダー
run mkdir -p "$WORK_DIR"
log "5/5 work dir: ok"

echo "$BASENAME: done. Next: run 'make check', then start with: cd ~/work && claude" >&2
