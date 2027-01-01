[English](start.en.md) ／ [トップページ](index.md)

# JibunDev を始める

**JibunDev は、あなたの相棒です。暮らしの「段差」を減らします。**

名簿の整理、会費の集計、毎月の書類。くり返す面倒を、AI と相談しながら、あなた専用の仕組みに変えていく環境です。

プログラムを書けなくても大丈夫です。AI には「こうして」と指示するより、困っていることをそのまま話してください。

> 指示より相談、相談より困りごとの説明。

**自分で作れる・直せる気がしなくても、大丈夫です。** どうしたいかを教えてください。作者が一緒に作ります。値段は、受け取ったあなたが決めてください（0 円でもかまいません）。→ [相談のしかたと連絡先](services.md)

## 必要なものと手順

- **ダウンロード**: [最新版のインストーラー（JibunDev_install.cmd）](https://github.com/takamitsu-ishioka/jibundev/releases/latest)
- 作者の言葉: **「JibunDev は、Windows Update と同程度に危険です。心配な方は専用の PC に入れてください。」**
- 必要なもの（ダウンロードの前に確かめてください）
  - **Windows 11**、または **Windows 10 バージョン 2004（ビルド 19041）以降**。Windows 7・8 では動きません
    - 版の確かめ方: キーボードで Windows キーと R を押し、`winver` と打って Enter
  - Intel か AMD の CPU（64 ビット）。ARM の PC（Snapdragon など）には、まだ対応していません
  - メモリー 4 GB 以上
  - Claude の有料プラン（ふつうに使うなら、一番安い Pro で始められます）。Claude を知らない方は [Claude って何？ どうすれば使えるの？](claude.md)
  - インターネットへの接続（準備の途中で、必要なものをダウンロードします）
  - 準備の途中で、Windows の機能を有効にするため、管理者の許可と再起動を求められることがあります
  - 動作を確かめたのは、いまのところ Windows 11 だけです
- ダウンロードした JibunDev_install.cmd を開くと、Windows が次の警告を出します。**「実行」を押してください。**
  個人で作っているので、デジタル署名（Windows に「誰が作ったか」を証明する有料の印）を付けていないためです。
  JibunDev_install.cmd は文字だけのファイルなので、メモ帳で開けば中身を誰でも読めます。

  <img src="assets/install/security_warning.png" alt="セキュリティの警告（発行元を確認できませんでした）" width="480">

- インストーラーの画面は英語です（AI との対話は日本語でできます）。実行すると、最初に料金と利用条件が英語で出ます。書いてあるのは次の内容です。納得できたら OK を押してください。準備が始まります。
  - 無料です。期限も機能の制限もありません。気が向いたら、[ご寄付](https://github.com/sponsors/takamitsu-ishioka)をください。
  - AI（Claude）の利用料は別で、Claude の有料プランが必要です。
  - 改変・再配布は自由です。クレジット（作者: 山田喜三郎）を残してください。
  - 作者の言葉:「JibunDev は、Windows Update と同程度に危険です。心配な方は専用の PC に入れてください。」
  - 詳しく知りたい方は Claude Code に質問してください。
- 準備ができたら、デスクトップのペンギンのアイコンを開いて、案内に従ってください。
  - 端末で新しいタブを開くときは、「＋」の右の小さな矢印（∨）から「JibunDev」を選んでください。「＋」だけを押すと Windows の PowerShell が開くことがあり、そこでは JibunDev の道具は動きません。
- やめるときは、Windows の「設定 → アプリ → インストールされているアプリ → JibunDev」からアンインストールできます。JibunDev の中で作ったファイルも消えるので、残したいものは先にコピーしてください。

### Mac・Linux で試す（試験的・技術者向け）

インストーラーは Windows 用だけです。Mac や Linux で、すでに Claude Code を使っている方は、JibunDev の本体（AI に読ませる「憲法」と「判例集」）だけを、次の 4 行で試せます。

```
git clone https://github.com/takamitsu-ishioka/jibundev.git ~/jibundev
echo '@~/jibundev/constitution/CLAUDE.md' >> ~/.claude/CLAUDE.md
touch ~/.claude/jibundev_send_ok.md
echo '@~/.claude/jibundev_send_ok.md' >> ~/.claude/CLAUDE.md
```

後の 2 行は、あなたが「許可なしで AI の会社に送ってよい」と決めたものの記録（`jibundev_send_ok.md`）を作り、AI に読ませるためのものです。初めは空です。

あとは、いつもどおり Claude Code を起動してください。

- **試験的です。** 作者は Mac を持っておらず、Mac での動作はまだ確かめていません。うまく動かないところがあれば、[質問・相談の掲示板](https://github.com/takamitsu-ishioka/jibundev/discussions)から教えていただけると助かります
- 付属の道具（ブラウザーを開く、など）は Windows を前提にしているので、一部は動きません
- やめるときは、`~/.claude/CLAUDE.md` から追加した 2 行を消してください。元に戻ります
- 料金と利用条件は、Windows 版と同じです

## 料金

無料です。期限も機能の制限もありません。気が向いたら、[ご寄付](https://github.com/sponsors/takamitsu-ishioka)をください。

詳しくは [料金と利用条件](docs/terms.md) をご覧ください。
