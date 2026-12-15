# 関連研究の候補

状態: 候補の一覧。どれもまだ本文を読んでいない。引用する前に、原典で書誌と内容を確かめる。  
「出典の確かさ」の列: 「検索」は 2026-12-15 に Web 検索で存在を確かめたもの、「記憶」は Claude Code の記憶によるもの（要確認）。  

## 1. 構造（4 層・オニオン）

| 文献 | 本稿との関係 | 出典の確かさ |
|---|---|---|
| J. Palermo, The Onion Architecture（ブログ、2008） | 依存の向きを内向きにそろえる構造。本稿は依存ではなく、情報の通り道を決める点が違う | 記憶 |
| A. Cockburn, Hexagonal Architecture（Ports and Adapters、2005） | 核を外界から切り離す考え方。Ghost と PLATON をアダプターと見ることもできる | 記憶 |

## 2. AI に与える文脈・規範

| 文献 | 本稿との関係 | 出典の確かさ |
|---|---|---|
| Chatlatanagulchai et al., Agent READMEs: An Empirical Study of Context Files for Agentic Coding（arXiv 2511.12884） | 1,925 リポジトリの 2,303 個の文脈ファイル（CLAUDE.md・AGENTS.md など）の実態調査。本稿の憲法は、この種のファイルを世界モデルとして育てる実践にあたる | 検索 |
| Context Engineering for AI Agents in Open-Source Software（arXiv 2510.21413） | AGENTS.md の書き方に決まった構造がまだ無いという報告 | 検索 |
| Mohsenimofidi et al.（arXiv 2602.14690、2026） | 2,923 リポジトリで設定の仕組みを 8 つに分類。文脈ファイルが主流 | 検索 |
| Lulla et al., On the Impact of AGENTS.md Files on the Efficiency of AI Coding Agents（arXiv 2601.20404、2026） | AGENTS.md があると実行時間とトークンが減るという小規模な実験 | 検索 |
| Y. Bai et al., Constitutional AI: Harmlessness from AI Feedback（arXiv 2212.08073、2022） | 「憲法」で AI の振る舞いを方向づける。本稿の憲法は学習時ではなく、利用者ごと・実行時に与え、判例から育てる点が違う | 記憶 |

## 3. 記憶・知識の外部化

| 文献 | 本稿との関係 | 出典の確かさ |
|---|---|---|
| P. Lewis et al., Retrieval-Augmented Generation（NeurIPS 2020） | 外部の知識を引いて生成する。本稿の世界モデルは、検索の対象ではなく、検査（LLint）を通す核として置く | 記憶 |
| C. Packer et al., MemGPT（arXiv 2310.08560、2023） | LLM に階層的な記憶を持たせる | 記憶 |
| J. S. Park et al., Generative Agents（UIST 2023） | 記憶・内省・計画を持つエージェント | 記憶 |
| J. Kolodner, Case-Based Reasoning（1993） | 事例から推論する。本稿の判例集にあたる | 記憶 |

## 4. 検証（DJC）

| 文献 | 本稿との関係 | 出典の確かさ |
|---|---|---|
| A. Avizienis, The N-Version Approach to Fault-Tolerant Software（IEEE TSE、1985） | 独立に作った複数の版で誤りに耐える。DJC の先行の考え方 | 記憶 |
| W. M. McKeeman, Differential Testing for Software（Digital Technical Journal、1998） | 複数の実装の出力を比べて誤りを見つける | 記憶 |

## 5. 安全（自然言語の境界）

| 文献 | 本稿との関係 | 出典の確かさ |
|---|---|---|
| K. Greshake et al., Not What You've Signed Up For（間接プロンプトインジェクション、AISec 2023） | 自然言語に限っても残る、意味への攻撃の代表 | 記憶 |

## 6. エンドユーザー開発

| 文献 | 本稿との関係 | 出典の確かさ |
|---|---|---|
| H. Lieberman, F. Paternò, V. Wulf（編）, End User Development（Springer、2006） | 利用者が自分で道具を作る研究の基礎 | 記憶 |
| AI 支援のエンドユーザー・コーディング（arXiv 2512.05666、NLPIR 2025 採録） | 非プログラマーが生成 AI で業務の道具を作る実現可能性 | 検索 |
| 情報処理学会誌 Vol.66 No.2（2025-02）特集「生成 AI の実社会への導入と乗り越えるべき壁」（デジタルプラクティスコーナー） | 同じ論文誌の読者層に向けた、生成 AI の実務導入の特集 | 検索 |

## 本稿の位置づけ（仮）

文脈ファイルの実態調査は増えているが、それを利用者ごとの世界モデルとして判例から育て、検査の層を通してしか触れさせない構造として報告したものは、今回の検索の範囲では見つからなかった。ただし、検索は浅いので、投稿の前にもう一度調べる。
