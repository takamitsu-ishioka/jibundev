# トップページの紹介（PLATON）の元

トップページの頭にある 2 つの紹介（はじめての方へ・技術者の方へ）の台本と、それを組み立てる道具です。  
組み立てたものは `../intro/` に置かれ、トップページ (`../index.md`) が iframe で埋め込みます。  
このフォルダーはサイトには出しません（`../_config.yml` の exclude）。

## 中身

| ファイル | 中身 |
|---|---|
| `general/`・`pro/` | はじめての方へ・技術者の方へ。`replay.json`（台本）、`defaults.tsv`（役ごとの既定の声）、`readings.tsv`（読み）、`credit.txt`（声のクレジット） |
| `voices.tsv` | 見る人が選べる声と、AivisSpeech の style_id |
| `onion.svg` | 技術者の方への紹介とカードで使う、玉ねぎの図 |
| `drafts.md` | 台本の下書き。採らなかった案も残す |
| `_build/` | 合成した声と組み立ての途中のもの。作り直せるので git に入れない |

## 作り直す

台本・読み・声を変えたら、AivisSpeech を起動して:

```
./intro_voices_synthesize.sh ~/projects/platon http://127.0.0.1:10101 curl   # 約 15 分
./intro_site_build.sh ~/projects/platon
```

既定の声だけを変えたときは、2 行目だけで済みます。

## 声の規約

声を足すときは、規約を読んでから `voices.tsv` に入れます。

- 銀芽・金苗（AI声優シリーズ）: 「AI声優-銀芽」「AI声優-金苗」の表記が必須。https://aiseiyou.com/
- まお・コハク・阿井田 茂・ろてじん: ACML 1.0。実在の人・団体・商品の批判や、誇大な宣伝には使えない
- 非営利の規約（ACML - Non Commercial など）の声は使わない。JibunDev は代金を受け付けるので、その紹介は営利に当たる
