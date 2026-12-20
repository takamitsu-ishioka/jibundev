# assets/og

ページが X・Facebook などに貼られたときに出る、カードの絵（1200×630）。`_config.yml` の `defaults` で、どのページにも付く。

- jibundev_card.png: アイコン（assets/icon/JibunDev2.png）に、題と「あなたの相棒です。暮らしの「段差」を減らします。」を足したもの（2026-12-20）。文を替えるときは、リポジトリの直下で次を実行する

```bash
printf 'あなたの相棒です。\n暮らしの「段差」を\n減らします。\n' | tools/jibundev_card_build.sh assets/icon/JibunDev2.png > assets/og/jibundev_card.png
```
