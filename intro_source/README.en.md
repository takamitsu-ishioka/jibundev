# Source of the Top Page Introductions (PLATON)

This folder holds the scripts for the two introductions at the top of the top page (For First-Time Visitors and For Engineers), and the tools that assemble them.  
The assembled output is placed in `../intro/`, and the top page (`../index.md`) embeds it via iframe.  
This folder is not published on the site (excluded in `../_config.yml`).

## Contents

| File | Contents |
|---|---|
| `general/`, `pro/` | For First-Time Visitors and For Engineers. `replay.json` (the script), `defaults.tsv` (the default voice for each role), `readings.tsv` (readings), `credit.txt` (voice credits) |
| `voices.tsv` | The voices viewers can choose from, and their AivisSpeech style_id |
| `onion.svg` | The onion diagram used in the introduction for engineers and on the cards |
| `drafts.md` | Drafts of the script. Rejected ideas are kept as well |
| `_build/` | Synthesized voices and intermediate build files. They can be regenerated, so they are not committed to git |

## Rebuilding

After changing the script, readings, or voices, start AivisSpeech and run:

```
./intro_voices_synthesize.sh ~/projects/platon http://127.0.0.1:10101 curl   # about 15 minutes
./intro_site_build.sh ~/projects/platon
```

If you only changed the default voices, the second line is enough.

## Voice Terms

When adding a voice, read its terms first, then add it to `voices.tsv`.

- Ginga and Kanae (AI Voice Actor series): the credit "AI声優-銀芽" / "AI声優-金苗" is required. https://aiseiyou.com/
- Mao, Kohaku, Aida Shigeru, and Rotejin: ACML 1.0. They may not be used to criticize real people, organizations, or products, or for exaggerated advertising
- Do not use voices under non-commercial terms (such as ACML - Non Commercial). JibunDev accepts payment, so its introductions count as commercial use
