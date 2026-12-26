[日本語](terms.md)

# JibunDev Pricing and Terms of Use

When a user asks a question, JibunDev's AI reads this document and answers from it. The screen shown at the start of installation is a shortened version of this document.

## Pricing

- It is free. So are LLint, Ghost and PLATON, which are installed with it, and so are JibunDevVital and Sobayonin, which are distributed separately.
- There is no trial period and no feature limit. No registration or authentication is required.
- If you feel like it, a donation is welcome. Whether or not you donate, you can use the same things. JibunDev does not check whether you have donated.
- We are not taking donations yet. How to donate will be posted here when we begin.
- Before December 26, 2026, the price was "9,800 yen if it proves useful." From that day on, it is free.

## AI Usage Fees

- The AI that works inside JibunDev is Claude Code. You need a paid Claude plan (for ordinary use, you can start with the cheapest one, Pro). You pay that fee to Anthropic; none of it goes to the author of JibunDev.

## Terms of Use (License)

- JibunDev (the constitution, collection of precedents, tools, and installer), together with LLint, Ghost, and PLATON, which are installed with it, and Sobayonin, is free to modify and redistribute.
- When you do, you must keep the credit (Author: Kisaburo Yamada).
- JibunDevVital alone is under AGPL-3.0, because parts of it are based on other people's software.
- Other software that JibunDev incorporates (such as Ubuntu and Claude Code) is subject to its own terms of use.

## About the Risks

- Words from the author (Kisaburo Yamada): "JibunDev is about as dangerous as Windows Update. If you're worried, install it on a dedicated PC."
- Main reasons (as known at 2026-12-10)
  - The AI inside JibunDev runs in a mode where it proceeds with its work without asking for permission (Claude Code's auto mode). The AI can also read and write files on the Windows side (under `/mnt/c`).
  - JibunDev uses a feature that runs Linux inside Windows (WSL). It shares its core components with other Linux environments on the same PC. In fact, an update to JibunDev once made it impossible to run Windows programs from a different Linux environment on the same PC (we have since turned off automatic updates of Linux and added a tool that checks things after each update; Claude Code still updates itself automatically).
  - During installation, we may enable Windows features and restart your PC.

## Contact Us

- If you are not sure you could make or improve something yourself, tell the author what you would like it to do. The author will help. Estimates are free (the work itself is paid; see [Services](../services.en.md)).
- For questions and advice, please use the [discussion board](https://github.com/takamitsu-ishioka/jibundev/discussions). If you want to tell the author something directly, ask JibunDev's AI and it will draft an email for you.
