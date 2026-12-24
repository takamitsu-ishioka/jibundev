[日本語](terms.md)

# JibunDev Pricing and Terms of Use

When a user asks a question, JibunDev's AI reads this document and answers from it. The screen shown at the start of installation is a shortened version of this document.

## Pricing

- It is 9,800 yen.
- Pay only when you try it and find it useful. If it isn't useful to you, it's free.
- There is no trial period and no feature limit. No registration or authentication is required. JibunDev does not check whether you have paid.
- Payment is by bank transfer. **Payments will be accepted starting April 1, 2027.** The bank account details will be posted here when we begin accepting payments.

## AI Usage Fees

- The AI that works inside JibunDev is Claude Code. You need a paid Claude plan (for ordinary use, you can start with the cheapest one, Pro). That fee is separate from the price of JibunDev, and you pay it to Anthropic.

## Terms of Use (License)

- JibunDev (the constitution, collection of precedents, tools, and installer), together with LLint, Ghost, and PLATON, which are installed with it, is free to modify and redistribute.
- When you do, please keep the credit (Author: Kisaburo Yamada).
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
- The contact for payments will be posted here when we begin accepting payments.
