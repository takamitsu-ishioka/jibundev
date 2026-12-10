[日本語](terms.md)

# JibunDev Pricing and Terms of Use

When a user asks a question, JibunDev's AI reads this document and answers it. The screen shown at the start of installation is a shortened version of this document.

## Pricing

- It costs 9,800 yen.
- Please pay only when you try it and find it "useful." If it isn't useful, it's free.
- There's no trial period and no feature limit. You don't need to register or authenticate. JibunDev doesn't check whether you've paid.
- Payment is by bank transfer. **We will start accepting payments on April 1, 2027.** We will post the bank account details here when we start accepting payments.

## AI usage fees

- The AI that works inside JibunDev is Claude Code. You need a paid Claude plan (the author uses the cheapest one, Pro). That fee is separate from the JibunDev price, and you pay it to Anthropic.

## Terms of Use (License)

- JibunDev (the constitution, precedents, tools, and installer) is free to modify and redistribute.
- When you do, please keep the credit (Author: Kisaburo Yamada).
- Other software that JibunDev bundles (such as Ubuntu and Claude Code) is subject to its own terms of use.

## About risks

- Words from the author (Kisaburo Yamada): "JibunDev is about as dangerous as Windows Update. If you're worried, please install it on a dedicated PC."
- Main reasons (as known at 2026-12-10)
  - The AI inside JibunDev runs in a mode where it proceeds with its work without asking for permission (Claude Code's auto mode). The AI can also read and write files on the Windows side (under `/mnt/c`).
  - JibunDev uses a feature that runs Linux inside Windows (WSL). It shares its core components with other Linux environments on the same PC. In fact, a JibunDev update once left another Linux environment on the same PC unable to run Windows programs (now, we have turned off automatic updates and added a tool that checks things after each update).
  - During installation, we may need to enable Windows features and restart your PC.

## Inquiries

- The contact point will be written here when we start accepting inquiries.
