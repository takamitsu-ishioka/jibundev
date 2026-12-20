# JibunDev（自分で開発）

解説（JibunDev の系の地図）: [https://takamitsu-ishioka.github.io/systems/jibundev.html](https://takamitsu-ishioka.github.io/systems/jibundev.html)  

いま使っている道具に満足していないヒトが、AI と対話しながら、その不便をなくす道具を自分で作れるようにする。

この README は作る側のためのもの。潜在顧客に見せる紹介ページは `index.md`（GitHub Pages の表紙: https://jibundev.starship.jp/ 。本文では実現手段を見せない。知りたい人は「読む」から）。

## 構成

| 場所 | 中身 |
|---|---|
| `constitution/` | 憲法。作者の世界モデルのうち、JibunDev の AI に持たせたいもの（事実・倫理・行動原則）を切り出し、1 行ずつ認めたもの。正本は S 式の `constitution.sexpr`。AI が読む `CLAUDE.md`・一覧 `constitution.tsv`・LLint が読む `constitution.wm.jsonl` は、どれも正本から作る（`constitution_build.sh`）。一覧の方を直したら `constitution_list_take.sh` で正本に入れる。ヒトは `constitution_review.sh` で 1 行ずつ認め、認めたままかは `constitution_check.sh` で確かめる。自分用に直すときは `constitution_mine_init.sh` で `_mine/` に自分の憲法を作る（作者の更新とぶつからない） |
| `precedents/` | 判例集。探索・比較・判断・失敗の記録 |
| `windows/JibunDev_install.cmd` | Windows 用インストーラー（薄いラッパー） |
| `windows/uninstall.cmd` | アンインストーラー |
| `linux/` | Linux 側の構築・検査スクリプト |
| `bin/` | 標準の道具（PATH に入る）。一つの道具は一つの仕事だけ。`claude_launch.sh`（Claude Code の起動）、`claude_session_*.sh`（会話の一覧・特定・今日の会話・Markdown への書き出し）、`browser.sh`、`vscode.sh`、更新と修復、作者へのメールの作成。一覧は `bin/README.md` |
| `tools/` | 作る側の道具。`jibundev_icon_build.sh`（アイコン）、`jibundev_card_build.sh`（貼られたときのカードの絵）、`glossary_terms_check.sh`（英語版に、対訳表 `docs/glossary.json` で「使わない訳」とした言葉がないかを探す） |
| `jibundev_model/` | jibundevモデル。JibunDev の理想と現実を左右に並べ、第三者（過去の自分を他人と見れば、作者自身も含む）が理解できるようにする。`ideal.jsonl`（理想。ヒトが決める）、`_observations.jsonl`（現実の観測の記録。git の外）。`tools/jibundev_model_build.sh` で `index.html` を作る（GitHub Pages で公開するため、作り直せるが git に入れる） |
| `Makefile` | `make build`（構築）と `make check`（検査） |
| `docs/decisions.md` | 探索の木（採用・棄却・保留とその理由） |
| `docs/terms.md` | 料金と利用条件。AI が質問に答えるときに読む。インストールの最初の画面はこれを短くしたもの |
| `index.md` | 紹介ページ（GitHub Pages の表紙）。配布・入門書・事例集・質問への入口 |
| `book/` | 入門書『実行可能な哲学書』（`README.md` が表紙と目次） |
| `start.md`・`claude.md`・`author.md`・`services.md` | 紹介ページから行くページ（始め方、Claude の説明、作ったひと、サービスメニュー） |
| `intro_source/`・`intro/` | 紹介ページの頭で再生する紹介（PLATON）。台本と組み立ての道具、組み立てた結果 |
| `paper/` | 論文の原稿と、投稿の作業場所 |
| `assets/`・`_includes/`・`_config.yml`・`CNAME` | 紹介ページのアイコン・カードの絵・計測と、GitHub Pages の設定 |
| `LICENSE` | 改変・再配布は自由。クレジット（作者: 山田喜三郎）を残す |

## インストールの流れ

1. 利用者が `windows/JibunDev_install.cmd` をダウンロードして実行する。
2. インストーラーが専用の Linux 環境（名前: JibunDev）を作る。利用者の既存の環境には触れない。
3. その中で、このリポジトリを取得して `make build` を実行する。LLint（憲法を眺める・認める・選ぶ画面を含む）・Ghost（自分の分身への質問）・PLATON（対話を動くページにする）を隣に入れ、会話を始めるときに憲法を確かめる部品を Claude Code の設定に足す。
   もう一度実行したときは、利用者が直した道具と憲法を残したまま、最新版にする（`bin/jibundev_update.sh`）。
4. デスクトップに「JibunDev」のショートカットを置く。開くのは `~/work` の端末だけ（端末と Claude Code は束ねない）。
5. 利用者は端末で `claude_launch.sh today` と打って Claude Code を始める。最初の 1 回だけログインを求められる。

アンインストールは `windows/uninstall.cmd`。JibunDev の環境だけを消す。

Mac・Linux では、インストーラーを使わず、本体（憲法と判例集）だけを試せる（試験的、2026-12-15 から）。`git clone` で `~/jibundev` に置き、`~/.claude/CLAUDE.md` に `@~/jibundev/constitution/CLAUDE.md` と `@~/.claude/jibundev_send_ok.md` の 2 行を足す。憲法は判例集を `~/jibundev/precedents/` で読むので、置き場所は `~/jibundev` に固定。手順は `start.md` の「Mac・Linux で試す」にある。
