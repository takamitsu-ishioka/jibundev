# JibunDev 標準の道具

端末を開くと、ここにある道具をそのまま使えます（PATH に入っています）。
端末と Claude Code は別のソフトウェアです。端末を開き、その中で `claude_launch.sh` で Claude Code を起動します。
一つの道具は一つの仕事だけをします。引数なしで動かすと使い方を表示します（`vscode.sh` だけは、VS Code を起動します。使い方は `--help` で出ます）。

| 道具 | 何をするか | 必要なもの |
|---|---|---|
| `claude_launch.sh` | Claude Code を起動する（`today` / `resume` / `new` / 会話番号 / 題名） | Claude Code |
| `claude_session_list.sh` | 会話の一覧を出す（`tsv` か `json`） | python3 |
| `claude_session_resolve.sh` | 会話番号か題名から、会話を一つに決める（`claude_launch.sh` が使う） | python3 |
| `claude_session_today_find.sh` | 今日このフォルダーで話した会話を探す（`claude_launch.sh` が使う） | python3 |
| `claude_session_to_tsv.sh` | 会話を、対話ログの原本（TSV、1 行 1 発言: 時刻・会話の ID・User か AI・本文）にして画面に出す。本文の改行は `\n` になるので、`grep` で発言が丸ごと見つかる。考えている途中の独り言や道具の出力は入らない | python3 |
| `claude_session_save.sh` | 会話の原本を `~/_dialogue_log/<始めた日時>_<会話の ID>.tsv` に保存する（`latest` か会話の ID）。Claude Code の生の記録は約 30 日で消えるが、原本は残る | python3 |
| `claude_session_save_hook.sh` | Claude Code が会話を詰め直す直前（PreCompact）と閉じるとき（SessionEnd）に、自動で原本を保存する（`make build` が設定に足す）。`claude -p` の会話は保存しない。`/exit` などで閉じたときは、保存中であることと結果を端末に英語で表示する。結果は `~/_dialogue_log/_hook.log` | python3 |
| `claude_session_to_markdown.sh` | 会話を Markdown にして画面に出す（原本を作ってから Markdown にする）。保存は `>` で行う | python3 |
| `dialogue_tsv_md.sh` | 原本（TSV）から、読む用の Markdown を作る。AI の名前を引数で渡す | python3 |
| `dialogue_tsv_text.sh` | `grep` で見つけた原本の行を、読める形に戻す | python3 |
| `life_log_explorer.sh` | LifeLog（あなたの探索の木: 何を考え、どれを選び、どれをやめたか）を、ブラウザーで見る。AI の提案に「はい・いいえ」で答え、候補を足す。この PC の中だけで動く | python3 |
| `life_log_print.sh` | LifeLog を端末に出す（`tree` = 木の全体、`leaves` = 判断待ちとまだ試していない候補、`json`） | python3 |
| `life_log_append.sh` | LifeLog に書き足す。Claude Code が使う。候補と提案を書くのは AI、判断はヒト。誤りがあれば何も書かない | python3 |
| `life_log_tell.sh` | 会話を始めるときに、LifeLog の今の状態を Claude Code に知らせる（`make build` が設定に足す）。`claude -p` の会話には何も出さない | python3 |
| `browser.sh` | URL やファイルを、Windows の既定のブラウザーで開く | Windows 側のブラウザー |
| `vscode.sh` | Windows 側の VS Code で、ファイルやフォルダーを開く | Windows 版の VS Code |
| `jibundev_update.sh` | JibunDev を最新版にする。自分で直した道具や憲法は残す。`JibunDev_install.cmd` をもう一度動かしたときも、これが動く | git、make、インターネット |
| `git_repo_update.sh` | git のリポジトリを、自分で直したファイルを失わずに最新版にする（`jibundev_update.sh` が使う）。両方が同じ行を直していたら、自分の版を残して知らせる | git、python3 |
| `jibundev_system_update.sh` | JibunDev の Linux を更新する。`check` は一覧だけ、`apply` は一覧を見せて更新する（`--confirm` で直前に y/N を聞く）。最後に `WSLInterop` を確かめる | sudo |
| `wsl_interop_fix.sh` | WSL から Windows のプログラムが動かなくなったとき（「Exec format error」）、登録を確かめて足し直す。`check` / `apply` | sudo |
| `jibundev_feedback_open.sh` | JibunDev の感想・不具合・要望を作者に送るメールの作成画面を開く（`mailto` か `gmail`）。下書きは stdin（1 行目が件名、空行、本文）。個人情報や秘密らしいものがあれば開かずに止まる。送信は利用者が押す。`--dry-run` は URL を出すだけ | python3、Windows 側のブラウザーかメールソフト |
| `jibundev_ghost_ask.sh` | 自分の分身（Ghost）に質問する。フォルダーの中身を読み、自分の憲法に沿って答える。読むだけ。質問は stdin。フォルダーの中身は AI の会社に送られ、Claude の利用枠を使う | `~/ghost`、`~/llint`、Claude Code |

`.py` は、同じ名前の `.sh` の中身です。`claude_session_list.py` は、会話の探し方をほかの 3 つの `.py` と共有しています。

## 使い方の例

```bash
claude_launch.sh today
claude_session_list.sh tsv
claude_session_to_markdown.sh 55bfa3fa-0ced-4daf-97ff-92a3b666a5ce > _sessions/first.md
claude_session_save.sh latest
grep -h 憲法 ~/_dialogue_log/*.tsv | dialogue_tsv_text.sh
browser.sh https://example.com
life_log_explorer.sh ~/_life_log/life_log.jsonl 太郎 8951 browser.sh
vscode.sh ~/work
echo 'このフォルダーは何のためのものですか？' | jibundev_ghost_ask.sh ~/work sonnet
```

## 注意

- LifeLog の記録は `~/_life_log/life_log.jsonl` に 1 つだけあり、あなたのものです。JibunDev の更新では触りません。Claude Code を始めるたびに、その末端（判断待ち・候補・やめたこと）が AI の会社に渡ります。渡したくなければ、`touch ~/_life_log/no_tell` を実行してください
- `claude_launch.sh` は、いつも Remote Control を付けて起動します。会話は claude.ai（Web・スマホ）からも見たり続けたりできます（自分のアカウントでログインしたときだけ）。
- 書き出した会話には個人情報が入ります。保存先は、名前が `_` で始まるフォルダーにして、git の履歴に入れないでください（`.gitignore` に `_*` が要ります）。
- 道具は、自由に直してかまいません。更新しても、直したところは残ります。更新の前の写しは `~/jibundev/.git/before_update/` にあります。
- `browser.sh` は、開くよう Windows に頼むだけです。本当に画面に出たかは分かりません。出ないときは、表示されたパスや URL をブラウザーに貼ってください。
- 秘密（パスワード・鍵・トークン）は、どの道具にも入っていません。設定ファイルも要りません。

## 由来

山田喜三郎が普段使っている道具を、誰の PC でも動くように直した版です。元の版から外したもの: 山田専用の決め打ち（パス・お客さんや仕事の名前）、Codex 用の道具。
