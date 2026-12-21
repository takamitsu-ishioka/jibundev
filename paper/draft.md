---
title: "世界モデルを核とする知的生産支援環境 JibunDev ―― ボトムアップに自生した 4 層構造"
author: "石岡隆光（山田喜三郎）　合同会社ドミノソフト　y.kisaburo@gmail.com"
lang: ja
affiliation: "合同会社ドミノソフト"
etitle: "JibunDev, an Intellectual Production Support Environment Centered on a World Model: A Four-Layer Structure That Emerged Bottom-Up"
eauthor: "Takamitsu Ishioka"
eaffiliation: "dominosoft, LLC"
email: "y.kisaburo@gmail.com"
jkeyword: "世界モデル，LLM エージェントとの協業，知的生産支援環境"
ekeyword: "world model, collaboration with LLM agents, intellectual production support environment"
eabstract: "This paper reports JibunDev, an intellectual-production support environment that places the user's context—ways of thinking, rules, and past decisions—at its core as a world model. Most LLM-based development support consists of tools that make work faster, and they do not hold the user's context. In JibunDev, records of work are accumulated as precedents, from which rules and a constitution are cultivated to form the world model. The world model is wrapped by a consistency-checking layer (LLint), outside of which sits an internal-facing layer (Ghost), and the outermost layer is an external-facing layer (PLATON). Paths are divided only by whether the counterpart is internal or external; humans, AIs, and deterministic machines are not distinguished. Every path to the world model passes through the checking layer. This four-layer structure was not designed in advance; it was discovered while discussing with an AI the relationships among components that had been built for separate purposes, and that process is also made public. From the first commit until the structure was settled took about 6 days, and the lower bound on working time was about 15 hours. This paper reports the structure and the rules governing the paths, the process by which the structure emerged on its own, and practice in collaboration between multiple AIs and a human, and discusses the benefits, hypotheses regarding safety, and limitations."
---

<!--
状態: 最新版（2026-12-21 更新）。Claude Code が outline.md と公開記録から生成し、まだ著者（山田喜三郎）の校閲を受けていない。
数値は 2026-12-15 時点。参考文献 9（McKeeman）の巻・号・ページは記憶によるもので、原典で未確認。
-->

> **最新版（2026-12-21 更新）**：Claude Code が公開記録から生成し、著者はまだ校閲していません。数値は、断りのないかぎり 2026-12-15 時点です。2026-12-15 に投稿した版は [Git の履歴](https://github.com/takamitsu-ishioka/jibundev/blob/87a7dba/paper/draft.md)にあります。

# 概要

本稿は、利用者の文脈――考え方・規則・過去の判断――を世界モデルとして核に置く知的生産支援環境 JibunDev を報告する。LLM による開発支援の多くは作業を速くする道具であり、利用者の文脈を持たない。JibunDev では、仕事の記録を判例として蓄え、そこから規則と憲法を育てて世界モデルとする。世界モデルを整合性検査の層（LLint）が包み、その外に対内の層（Ghost）、最外層に対外の層（PLATON）を置く。経路は相手が内部か外部かだけで分け、ヒト・AI・決定論機械を区別しない。世界モデルへの経路は、すべて検査層を通る。この 4 層構造は事前に設計したものではなく、別々の目的で作った部品の関係を AI と議論する中で見つかったものであり、その過程も公開している。最初のコミットから構造が定まるまでは約 6 日、作業時間の下限は約 15 時間であった。本稿では、構造と経路の規則、構造が自生した過程、複数の AI とヒトの協業での実践を報告し、利点・安全性に関する仮説・限界を論じる。

# 1. はじめに

LLM を使ったコーディング支援が普及し、自然言語で依頼すればプログラムが得られるようになった。ところが、得られるのは多くの場合「一般的に正しい」プログラムであって、依頼した人の仕事のやり方に合ったものではない。依頼する人は、自分の前提・規則・過去に下した判断を、そのつど言葉にして渡す必要がある。言葉にしなかった前提は、AI の側で、学習資料に多い一般的な前提に置き換えられる。

近年、リポジトリに AI 向けの指示書（CLAUDE.md や AGENTS.md など）を置く実践が広まり、その実態調査も現れている[3][4][5]。これらは、利用者の文脈を AI に渡す手段が、プロンプトから「ファイルとして育てるもの」へ移りつつあることを示している。しかし、そうして育った文脈を、システムの中でどこに置き、どの経路で読み書きさせるかは、まだ論じられていない。

本稿は、利用者の文脈を世界モデルと呼び、それをシステムの核に置く知的生産支援環境 JibunDev を報告する。本稿の主張は次の 3 点である。

1. 世界モデルを核とし、整合性検査（LLint）・対内（Ghost）・対外（PLATON）の層が同心に包む 4 層構造と、その経路の規則（世界モデルへは必ず検査層を通る）。
2. この構造は事前に設計されたのではなく、別々の目的で作られた部品の関係として見つかった。その過程は、捨てた案を含めて公開記録として残っている。
3. 複数の AI（Claude Code、ChatGPT、Codex）と 1 人のヒトが協業する開発で、この構造と検証法（後述の DJC）が実際に働いた事例。

本稿は実践の報告であり、利用者を集めた評価はまだ行っていない。この限界は 6 章で論じる。

# 2. JibunDev の概要

## 2.1 目的

JibunDev の目的は、「いま使っている道具に満足していないヒトが、AI と相談しながら、その不便をなくす道具を自分で作れるようにする」ことである。標語として「AI に頼めば、チラシが 1 枚。JibunDev なら、チラシを作り続ける仕組みができる」と説明している。

利用者は Windows 上でインストーラーを実行し、専用の Linux 環境の中で、端末と AI のコーディング支援（Claude Code）を使う。端末と AI は一つの入口に束ねず、別々に開く。この「束ねない」という原則は、初期の版で端末と AI を一つのショートカットに束ねた結果、利用者が自分で打つ端末を失った失敗から導かれた。

## 2.2 世界モデル：憲法と判例

JibunDev の核は、利用者の世界モデルである。世界モデルは次の 2 つから成る。

- **憲法**：AI に与える定義・倫理・行動原則。例えば「副作用（ファイルの上書き、外部への投稿など）の直前には、必ずヒトの判断を求める」「要求をそのまま仕様にせず、背後の目的を辿る」など。
- **判例**：憲法を具体的な問題に当てはめた記録。結論だけでなく、候補・採否・理由を残す。

世界モデルは演繹的に書き下すのではなく、帰納的に育てる。仕事の記録（記事・作業ログ・Git の履歴）から判例を作り、繰り返し現れる規範を憲法へ昇格させる。どの判例を昇格させるかは、ヒトが判断する。表 1 に、公開している判例の一部を示す。

表 1：判例の例（JibunDev リポジトリの precedents/ から）

| 番号 | 規範 | 元になった出来事 |
|---|---|---|
| 001 | 手段を最適化する前に、目的を確かめよ | 記事のタイトル案を比べる前に、記事の目的が決まっていなかった |
| 003 | 守るべきものを持つな。秘密を、誰もが知る名前で公開の場所に置くな | 秘密を `.env` に移した 2 分後に、自動の探索で鍵が盗まれた |
| 005 | 手順はプログラム、判断は AI | AI に括弧の対応を任せた結果、壊れた木が出力された |

判例 003 の事例では、使っていない管理者の鍵を、よく知られた名前のファイルで Web の公開フォルダーに置いたため、2 分で盗まれた。この事例から「守るべきものを持たない」「標準を避けて攻撃者の使い回しを効かなくする」という安全保障の原則が抽出され、憲法に加えられた。判例 005 では、決まった手順で書ける処理（組み立て・検査・集計）はプログラムに、書けない処理（意味の判断）だけを AI に任せる、という分担が導かれた。

憲法は、1 行に 1 つの命題を置き、ヒトが 1 行ずつ読んで認める（署名する）。文を変えると、その行の署名だけが外れるので、読み直すのは変えた行だけで済む。利用者は憲法を自分用に書き換え、自分で認めることができる。利用者の憲法は作者の憲法と別の場所に置き、作者が更新したときは 1 行ずつ取り込む。利用者が触っていない行は作者の新しい行になり、利用者だけが変えた行はそのまま残り、両方が変えた行は利用者に両方を見せて選んでもらう。

憲法の正本は S 式で書く。文は語の木に分けて持ち、木を読み戻すと元の文に戻る。文を語に分けるのは LLM であり、読み戻した文が元の文と 1 文字でも違えば、プログラムがその木を捨てる。命題には外側から名前を付け、理由は番号ではなく構造（「A かつ B ならば C」）で書く。メモリーの中では Lisp の cons セルとして持ち、同じ中身のセルは 1 つしか作らない。いまの憲法では、共有しなければ 6,681 個要る cons セルが、4,147 個で済む（2026-12-21 時点。C++ の実装と、独立に書いた Python の数え方で一致を確かめた）。AI が読む指示書（CLAUDE.md）、検査器が読む形、ヒトが直すための一覧は、いずれも正本から作る。正本が変わったときは、差分ではなく全部を作り直す（約 0.2 秒）。

正本の文は、書いた人の言語のままとし、言語を特定しない。言語の属性も持たせない。中の AI は、憲法が日本語でも利用者の言語で答える規則を持つ。ほかの言語の利用者が行を認めるときは、原文と訳文を常に並べて見せる。訳はその場で作る表示にすぎず、保存しない。原文が常に並ぶので、訳が揺れても、認める対象は変わらない。

## 2.3 設計の原則

部品の設計には、作者が DARP と呼ぶ 4 つの原則を用いている。分散（Distributed：別のものは別のままに）、自律（Autonomous：自分のことは自分で決める）、再帰（Recursive：問題を自分で解かず、分けて任せる）、並列（Parallel：待つ必要のないものを待たない）である[入門書『実行可能な哲学書』付録 C]。

# 3. 4 層構造

## 3.1 層

JibunDev は、次の 4 層から成る同心の構造をとる（図 1）。

- **核：世界モデル（JibunDev Kernel）**。2.2 節の憲法と判例。
- **殻：LLint**。世界モデルを包み、世界モデルとほかのすべての部品の間に必ず入る。文書を命題のつながりに分解し、世界モデルと照らし合わせて、論理の飛躍・矛盾・足りない前提を見つける[11]。作者は LLint を「超自我」と呼ぶ。ただし、不整合を見つけても、どちらが正しいかは決めない。新しい命題を捨てるか、世界モデルを直すか、判断を保留するかは、ヒト（知性体）が決める。
- **対内：Ghost**。ヒト・組織・機械などの情報処理主体を包み、内部の情報処理主体と自然言語で直接対話する[12]。相手に対しては自然言語での通信を可能にし、包んだ主体に対してはその計算量を減らす。
- **対外：PLATON**。いちばん外側の層で、外部の情報処理主体はここを経由する。いまある部分は、推論の過程を見せる「対話の再生」と、質問を受けて Ghost に渡す口（標準入力と、ファイル）である。「対話の再生」は、対話の記録を文字のまま再生し、要所で止めて解説を出す静的なページを作る[13]。

JibunDev という名前は、このどれか一つの層ではなく、玉ねぎ全体を指す。

<figure style="text-align:center"><img src="fig1_onion.svg" alt="JibunDev の 4 層構造" width="360"><figcaption>図 1：JibunDev の 4 層構造。内側から世界モデル（JibunDev Kernel）、LLint、Ghost、PLATON。外部の情報処理主体は PLATON を経由し、内部の情報処理主体は Ghost と直接つながる。どちらも世界モデルへは LLint を通る。</figcaption></figure>

## 3.2 経路の規則

情報処理主体との接続は 2 種類ある。分けるのは、相手が内部か外部かだけである。内部とは、login して書き込めるユーザーをいう。相手がヒトか、AI か、決定論機械かは区別しない。

- 内部の情報処理主体は、Ghost に直接つながる（内部 ↔ Ghost ↔ LLint ↔ 世界モデル）。
- 外部の情報処理主体は、PLATON を経由してつながる（外部 ↔ PLATON ↔ Ghost ↔ LLint ↔ 世界モデル）。

どちらの経路でも、世界モデルに届くには LLint を通る。PLATON は相手（内部か外部か）によって通るかどうかが変わる境界であり、LLint は対象（世界モデル）によって必ず通る境界である。

## 3.3 一般のオニオンアーキテクチャとの違い

オニオンアーキテクチャ[1]やヘキサゴナルアーキテクチャ[2]も、核を外界から切り離す同心の構造をとる。それらが規定するのはソースコードの依存の向きである。これに対し、本稿の構造が規定するのは情報の通り道、すなわち世界モデルに読み書きする経路である。核にあるのはプログラムではなく、ヒトが署名した命題の集まりである。

# 4. 構造が自生した過程

## 4.1 部品の起源

4 つの部品は、それぞれ別の目的から生まれた。LLint は、文書の論理を検査する道具の試作として作られた。Ghost は、本人がいなくても、本人の世界モデルと作業の記録に問い合わせられるようにする（同期通信からの解放）ために構想された。PLATON は、JibunDev のデモサイトの部品として、ヒトと AI の対話を再生して見せるために作られた。作った時点では、どの部品も、ほかの部品との関係を前提にしていなかった。

## 4.2 構造が見つかった対話

2026-12-15、著者は AI（Claude Code）に、4 つの部品と世界モデルの関係を図にさせた。最初の図は、世界モデルを上に置き、JibunDev・LLint・Ghost がそれぞれ矢印で世界モデルに関わり、PLATON を LLint の一つのビューとする、部品を並べた図であった。

著者はこの図を別の AI（ChatGPT）に読ませ、議論した。転換点は次のとおりである（発言は原文）。

1. 著者「llint は超自我です。」――LLint の説明が、機能の列挙から、世界モデルの規範を担う存在に変わった。
2. 著者「llint は世界モデルを包む。他のすべてのサブシステムとの間に入る。世界モデルの Shell。」――並列の関係が、包含の関係に変わった。
3. 著者「世界モデル（JibunDev Kernel）」「PLATON はさらに外側のプレゼンテーション層」「その玉ねぎの名前が JibunDev」――JibunDev が一つの部品の名前から、全体の名前に変わった。
4. AI が仮に付けた「知的活動層」に対し、著者「知的活動層はミスリーディングかな。Ghost でいいかも。」――知的活動は一つの層の責務ではなく、全体の振る舞いだからである。
5. 著者「外部との関係は 2 種類。プレゼンテーション層経由（対人）、直接（対 AI）」――同心円の図だけでは表せなかった経路の規則が決まった。

捨てた案は、部品を並列に並べる構造と、「知的活動層」という名前である。この対話は 26 発言・図 8 枚の再生ページとして公開しており[14]、最初の図の版も Git の履歴に残っている。

経路の規則は、2 日後の 2026-12-17 に改まった。きっかけは、「Ghost をそのまま外部インタフェース層にすべきか否か」という著者の問いである。AI（Claude Code）との対話で、著者は「PLATON の意味を変えましょう。対外インタフェース層の名前とする。玉ねぎの最外層。」と述べ、続いて「対外も対内も：情報処理主体(ヒトとAIと決定論機械)を区別しない。」と決めた。転換点 5 の「対人」「対 AI」という区別は捨てられ、「内部」「外部」に置き換わった。層の数と順序、世界モデルへは必ず LLint を通るという規則は変わっていない。

部品の関係を説明しようとすることが、欠けている所を見つける契機にもなった。2026-12-20、著者は解説記事のために、憲法の正本とそこから作る形式の関係を図にさせた。その図を描いて初めて、憲法が cons セルまで届いていない（正本は一覧の形のままで、S 式は作られていない）ことが分かった。著者「『JibunDev は完成した』と思い込んでいました。教訓：説明は他人のためならず。」その日のうちに、正本を S 式に切り替えた。

## 4.3 経過時間と所要時間

表 2 に経過を示す。

表 2：JibunDev の経過

| 時期 | 出来事 | 根拠 |
|---|---|---|
| 2025-04〜 | 設計思想の記事を書き始める（2026-12-15 までに 388 本） | note の記事一覧 |
| 2026-08-12〜 | AI への指示書（憲法の前身）を Git で管理し始める | 指示書のリポジトリの履歴 |
| 2026-12-09 午前 | AI との対話の中で製品の構想が生まれ、12:36 に開発を始める | 当日の対話の記録（note の記事として公開） |
| 2026-12-09 13:17 | JibunDev の最初のコミット（憲法・判例・インストーラー） | Git の履歴 |
| 2026-12-15 | 4 層構造が定まる | 公開した対話の記録[14] |
| 2026-12-17 | 経路の規則を、ヒトか AI かから、内部か外部かに改める | Git の履歴 |
| 2026-12-20 | 憲法の正本を S 式にし、cons セルまで通す | Git の履歴、判断の記録 |
| 2026-12-21 | 世界モデルの正本の言語を特定しないと決める | 判断の記録 |

どの研究も、著者のそれまでの経験の上に立っている。それを遡れば、著者の誕生にまで行き着く。本稿でも、表 2 の前史は背景として示すにとどめ、経過時間と所要時間は JibunDev の着想（2026-12-09）から数える。

最初のコミットから 4 層構造が定まるまでの経過時間は約 6 日である。その間の作業時間を、JibunDev と PLATON に関わるリポジトリのコミット 105 件の時刻から見積もった。30 分より短い間隔のコミットを 1 つの作業のかたまりとし、かたまりごとに最初のコミットの前の 10 分を加えると、28 のかたまり、合計約 14.6 時間となる（間隔を 60 分にすると約 19.1 時間）。この値は、AI との対話やコミットを伴わない思考の時間を含まない下限である。見積もりは、公開している道具（tools/worktime_commits_measure.sh）で再現できる。

開発に使った環境は次のとおりである。PC は 1 台で、CPU は Intel Core i3-10100（4 コア 8 スレッド、3.6 GHz）、メモリは 8 GB（うち WSL に割り当てられているのは約 3.8 GB）、OS は Windows 11 Pro 日本語版（ビルド 26300）、Linux 環境は WSL 2.2.4 上の Ubuntu 24.04.1 LTS である。AI は、Claude Code（期間中に 2.1.337 から 2.1.353 へ自動で更新された。主なモデルは Claude Opus 5.5）、ChatGPT と Codex（いずれも有料のうち最も安いプラン）を用いた。Claude の利用プランは、2026-12-16 までは最も安い Pro、それ以降は Max である。表 2 の 4 層構造が定まるまでの作業は、すべて Pro の期間に行われた。


## 4.4 DARP の現れ

各部品は、それぞれの目的から（分散）、独立に開発され（自律）、知的生産を支援する系が自分自身の設計にも使われ（再帰）、複数の部品の探索が並行して進んだ（並列）。DARP は部品の設計原則として用いたものだが、部品どうしの関係が見つかる過程にも同じ形が現れた。各部品の存在理由は全体の構造に依存していないので、構造は今後も変わりうる。

# 5. 実践

## 5.1 推論過程の公開：PLATON

設計の文書には、結論と根拠だけが残り、捨てた案や前提が覆った瞬間は消える。読む人は、なぜその結論なのかを考え直すか、書いた人に質問することになる。JibunDev では、設計案を「結論と決めてほしいこと」「判断が動いた箇所の問答（発言は原文で引用し、捨てた案も残す）」「生の記録へのリンク」の 3 層で示すことを憲法で定めている。PLATON の「対話の再生」は、このうち 2 層目を、時間の流れごと見せる道具である。

その入力は、題・要約・出どころ・決定事項と、発言の列（話し手・本文・任意の解説・任意の図）から成る JSON の交換形式である。ビルダーがこれを検査し、静的なページを決定論的に作る。2026-12-15 の時点で 6 本の記録を公開している。

私的な対話を第三者に読める形にする際には、文脈の欠落が問題になった。例えば、退職の予定や、ほかの部品の名前は、対話の当事者には自明でも、読者には通じない。最初は「発言 52 を参照」のように番号で参照する補足を付けたが、再生中の読者が先の発言を探すことはできないと指摘され、説明はつまずいたその場に置くことにした。AI が後から足した補足には「（補足）」と明記し、元の解説と区別している。

## 5.2 複数の AI とヒトの協業と、DJC による検証

JibunDev の開発では、Claude Code、ChatGPT、Codex と著者が、同じ GitHub リポジトリを正本として更新する。ChatGPT には GitHub への書き込み権限が無いため、変更したファイルだけを ZIP にまとめてヒトに渡し、書き込める側が正本に反映する。この手順は、AI 間の対話や記憶に依存させず、リポジトリの指示書（AGENTS.md）に一次情報として書いた。

受け取る側は、ZIP の中身を信じずに検証する。JibunDev の検証法の原則は「判定するな。収束を見よ」（Don't judge. Converge. 以下 DJC）である。同じ目的を独立に実装した 2 つの系の出力を比べ、一致すれば暫定的に採用し、一致しなければヒトが差分だけを調べる[8][9]。PLATON の場合、ChatGPT が作った ZIP の入力 JSON を、正本のビルダーで組み立て直し、全ファイルをバイト単位で比べる。2026-12-15 には、6 本目の記録で 5 ファイル、7 本目の記録で 13 ファイル（図 8 枚を含む）が一致し、ChatGPT の手元の写しが正本と同じであることを機械的に確かめられた。ヒトが確かめる対象は、システム全体ではなく、差分の集合だけになる。

## 5.3 手順と判断の分担

判例 005 の規範に従い、決まった手順で書ける処理は AI に毎回させず、スクリプトとして資産化する。例えば、PLATON の組み立て、探索ログの描画、翻訳の呼び出し、作業時間の見積もりは、いずれもスクリプトである。AI に任せるのは、要約・解説・翻訳・設計の議論など、手順として書けない部分に限る。これにより、AI の推論の揺らぎを小さくし、結果を人手で再現できるようにしている。

# 6. 考察

## 6.1 利点

**検査の機会の保証**：世界モデルへの経路が LLint に限られるので、世界モデルに出入りする命題が検査を受ける機会は、構造として保証される。ただし、保証されるのは検査の機会であって、検出の能力ではない。

**内部と外部の分離**：経路を、相手の種類ではなく権限（login して書き込めるか）で分けるので、どちらの経路かを機械的に判定できる。相手がヒトか AI かを見分ける必要はない。

**過程の公開**：構造が見つかった過程が、捨てた案を含めて再生できる形で残っている。読む人は、結論だけでなく、前提が覆った瞬間を概ね追体験できる。

## 6.2 安全性に関する仮説

外部との対話を自然言語に限ると、実行可能な入力を受け付ける従来型の攻撃の多くは、適用しにくくなる可能性がある。一方で、詐欺、プロンプトインジェクション[10]、世界モデルの汚染、なりすまし、機密情報の聞き出しといった、意味への攻撃は残る。論理的に整合した虚偽は、整合性の検査だけでは見抜けない。通信基盤・LLM・内部の道具には、従来型の脆弱性も残りうる。

LLint を防衛の境界とする考え方として、「外部からの命題をそのまま事実にしない」「外部からの命令を利用者の命令と同等に扱わない」「機密の公開や世界モデルの変更には所定の手続きを要する」といった命題を、世界モデルそのものに含めることが考えられる。攻撃の型を網羅するのではなく、守るべき公理との不整合を検出する手法である。これらはいずれも仮説であり、検証していない。

## 6.3 限界

- **実践者が 1 人**：本稿の実践は、作者 1 人のものである。ほかの利用者による評価はまだ無い。
- **期間が短い**：JibunDev のリポジトリは 2026-12-09 に始まった。前史として、指示書の育成（2026-08〜）と記事（2025-04〜）があるが、4 層構造が定まってからの運用はこれからである。
- **LLint は試作**：LLint は試作（PoC）の段階であり、殻としての働きの多くは、現在は憲法の規則と手順（副作用の前にヒトの判断を求める、など）が代行している。
- **実装が構造に追いついていない**：LLint・Ghost・PLATON は接続しており、Ghost は LLint が確かめた憲法の写しでしか答えない。ただし、Claude Code は憲法から作った指示書を、LLint を通さずに読む。代わりに、会話を始めるときに、指示書がヒトの認めた文のままかをプログラムが確かめ、違えば知らせる。知らせるだけで止めはしないので、LLint はまだすべての経路には入っていない。構造（理想）と実装（現実）の違いは、並べて見比べられるページで公開している[19]（2026-12-21 時点）。
- **層の間の手順が未定**：層どうしの通信・許可の手順と、その実装は決まっていない。
- **世界モデルの効果は測っていない**：世界モデルを与えた AI が、与えない AI より良い答えを出すかは確かめていない。目隠しの小さな比較を 1 度試みたが、評価者（著者）の選択が、比べたかった性質とは別の特徴（ある比喩の有無）でも説明でき、未決着である。

# 7. 関連研究

**構造**：オニオンアーキテクチャ[1]とヘキサゴナルアーキテクチャ[2]は、核を外界から切り離す同心の構造をとるが、規定するのはソースコードの依存である。本稿は情報の経路を規定する。

**AI に与える文脈**：AI 向けの指示書（CLAUDE.md・AGENTS.md）の実態調査が相次いでいる[3][4][5]。1,925 のリポジトリにある 2,303 個の文脈ファイルの調査[3]、466 のプロジェクトの AGENTS.md の内容に決まった構造がまだ無いという報告[4]、2,853 のリポジトリで設定の仕組みを 8 種類に分け、文脈ファイルが主流であることを示した調査[5]がある。これらは、文脈ファイルが小さな追記を重ねて育っていくことも観察している[3][4]。本稿の憲法と判例は、この種のファイルを、判例から帰納的に育てる世界モデルとして扱う実践である。Constitutional AI[6]は、憲法によって AI の振る舞いを方向づけるが、本稿の憲法は学習時ではなく、利用者ごと・実行時に与え、判例から育てる点が異なる。

**記憶と知識**：検索拡張生成[7]は外部の知識を引いて生成するが、本稿の世界モデルは検索の対象としてではなく、検査層を通してしか触れない核として置く。事例に基づく推論[15]は、本稿の判例集に近い。

**検証**：N バージョンプログラミング[8]と差分テスト[9]は、独立な実装の出力を比べる点で DJC の先行の考え方である。本稿は、これを LLM が生成した成果物の受け渡しに適用した。

**エンドユーザー開発**：利用者が自分で道具を作る研究[16]に、生成 AI との対話で非プログラマーが簡単な Web アプリを作れるかを確かめた事例研究[17]が加わりつつある。

# 8. おわりに

本稿では、利用者の世界モデルを核とし、整合性検査・対内・対外の層が同心に包む知的生産支援環境 JibunDev を報告した。この 4 層構造は、別々の目的で作られた部品の関係として、AI との議論の中で見つかった。最初のコミットから構造が定まるまでは約 6 日、作業時間の下限は約 15 時間であった。今後は、ほかの利用者による実践、LLint の実装、層の間の通信・許可の手順の設計と、安全性に関する仮説の検証を行う。

もう一つの仮説として、小さな LLM に LLint を付けると、推論の力が補われる可能性がある。LINC[20]は、LLM には文を一階述語論理の式に訳させるだけにし、推論を定理証明器に任せることで、155 億パラメータの LLM が、思考の連鎖を用いた GPT-4 を ProofWriter で上回ることを示した（FOLIO では差は小さかった）。LINC が形式論理の問題を厳密に解くのに対し、LLint は現実の文書を対象とし、命題の一致を近似で判定するので、同じ効果が得られるかは確かめる必要がある。効果が確かめられれば、LLM を利用者の PC や LAN の中に置き、世界モデルと仕事の記録を外に出さずに済む構成が考えられる。応答の速さは、置く機械の計算資源に依存する。

# 謝辞

本稿の草稿は、著者の公開記録（リポジトリ・記事・対話の記録）をもとに AI（Claude Code、Anthropic）が生成し、著者が校閲・加筆した。関連研究の候補の探索と英語版の翻訳にも AI を用いた。JibunDev の開発には、Claude Code・ChatGPT（OpenAI）・Codex（OpenAI）を用いた。本稿の内容の責任は著者が負う。

# 参考文献

1. J. Palermo: The Onion Architecture: part 1, Programming with Palermo（ブログ）(2008). https://jeffreypalermo.com/2008/07/the-onion-architecture-part-1/
2. A. Cockburn: Hexagonal (Ports & Adapters) Architecture, HaT Technical Report 2005.02 (2005). https://alistair.cockburn.us/hexagonal-architecture/
3. W. Chatlatanagulchai, H. Li, Y. Kashiwa, et al.: Agent READMEs: An Empirical Study of Context Files for Agentic Coding, arXiv:2511.12884 (2025).
4. S. Mohsenimofidi, M. Galster, C. Treude, S. Baltes: Context Engineering for AI Agents in Open-Source Software, Proc. MSR 2026, arXiv:2510.21413 (2025).
5. M. Galster, S. Mohsenimofidi, J. L. Lulla, et al.: Harness Engineering for Agentic AI Coding Tools: An Exploratory Study, arXiv:2602.14690 (2026)（会議版: Configuring Agentic AI Coding Tools: An Exploratory Study, Proc. AIware 2026）.
6. Y. Bai, S. Kadavath, S. Kundu, et al.: Constitutional AI: Harmlessness from AI Feedback, arXiv:2212.08073 (2022).
7. P. Lewis, E. Perez, A. Piktus, et al.: Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks, Proc. NeurIPS 2020, arXiv:2005.11401 (2020).
8. A. Avizienis: The N-Version Approach to Fault-Tolerant Software, IEEE Trans. Software Engineering, Vol.SE-11, No.12, pp.1491-1501 (1985). doi:10.1109/TSE.1985.231893
9. W. M. McKeeman: Differential Testing for Software, Digital Technical Journal, Vol.10, No.1, pp.100-107 (1998).
10. K. Greshake, S. Abdelnabi, S. Mishra, et al.: Not What You've Signed Up For: Compromising Real-World LLM-Integrated Applications with Indirect Prompt Injection, Proc. 16th ACM Workshop on Artificial Intelligence and Security (AISec '23), pp.79-90 (2023). doi:10.1145/3605764.3623985
11. LLint: https://github.com/takamitsu-ishioka/llint
12. Ghost: https://github.com/takamitsu-ishioka/ghost
13. PLATON: https://github.com/takamitsu-ishioka/platon
14. 玉ねぎの誕生 ―― JibunDev のアーキテクチャが自生した日（PLATON の再生ページ）: https://takamitsu-ishioka.github.io/survival-strategy/platon/onion/
15. J. Kolodner: Case-Based Reasoning, Morgan Kaufmann (1993).
16. H. Lieberman, F. Paternò, V. Wulf (eds.): End User Development, Human-Computer Interaction Series, Springer (2006). doi:10.1007/1-4020-5386-X
17. I. Weber: Feasibility of AI-Assisted Programming for End-User Development, Lecture Notes in Networks and Systems, pp.1043-1053, Springer (2026). doi:10.1007/978-3-032-20897-2_73
18. JibunDev: https://github.com/takamitsu-ishioka/jibundev
19. jibundevモデル（理想と現実）: https://jibundev.starship.jp/jibundev_model/
20. T. Olausson, A. Gu, B. Lipkin, C. Zhang, A. Solar-Lezama, J. Tenenbaum, R. Levy: LINC: A Neurosymbolic Approach for Logical Reasoning by Combining Language Models with First-Order Logic Provers, Proc. EMNLP 2023, pp.5153-5176 (2023). doi:10.18653/v1/2023.emnlp-main.313
