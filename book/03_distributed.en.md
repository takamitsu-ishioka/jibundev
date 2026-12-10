[日本語](03_distributed.md)

# Chapter 3: Decentralization — Don't Bundle

**Conclusion: Keep separate things separate. When you're tempted to bundle them for convenience, don't. Instead, write down the steps for combining them.**

## The Disease of the Urge to Bundle

Humans have a habit of wanting to merge similar things into one. One counter, one button, one system. Merging looks convenient at that moment.

But when you bundle separate things into one, the following happens:

- When you want to change one, you drag the other along with it.
- When one breaks, both become unusable.
- Someone who wants to use only one of them can no longer do so.

## A Real Example: Bundling the Terminal and the AI, and Losing the Terminal for Typing by Hand

This happened on the first day of JibunDev's development (2026-12-09). I set it up so that double-clicking an icon on the desktop would open a terminal (a screen for operating the computer with text) and start the AI (Claude Code) right away. It looked convenient.

But the author soon noticed: "I don't have a terminal for manual use." The AI had taken over the terminal, leaving no place to type commands by hand.

The author's remark was this:

> Make it explicit that the terminal and claude are separate pieces of software. To that end, don't "bundle" the terminal and claude in the first place.

In today's JibunDev, the icon only opens a terminal. The AI is started by typing `claude_launch.sh today` inside the terminal. The two entry points remain separate, and how to combine them is written as a one-line instruction.

Even an AI can give in to the urge to bundle. That is why this is worth writing down as a rule.

## Don't Unify Things That Merely "Can" Be Unified

> **Don't unify things that "can" be unified. Unify the things that "have no choice but" to be unified.**

A component merged because things look alike ends up full of forced branching once the dissimilar parts appear. If you cram "things that look alike but aren't" into one mechanism, steps (Chapter 1) end up hidden inside it.

This idea applies to time as well.

- Data kept "in case we use it someday"
- Keys with no expiration
- Permissions that are always open
- Mechanisms built with the future in mind that aren't needed now

These are unification along the time axis, where "now" and "the future" share the same thing. Because it arises from "doing nothing" — not having deleted it — it's hard to notice. (In Chapter 9, we'll look at a real case where exactly this was stolen.)

> **Share only where you have no choice but to share, and only for as long as you have no choice but to share.**

## Build Small, Combine Small

UNIX, an OS born 50 years ago, has this way of thinking:

> Let one tool do only one job. Accomplish big jobs by combining small tools.

JibunDev's tools are built this way too. The tool that lists conversations, the tool that identifies a single conversation, and the tool that writes a conversation out as text are all separate. The big job of "opening today's conversation" is accomplished by combining them.

Small tools are easy to understand, easy to fix, and easy to replace. Even if one breaks, the others keep working.

---

**In the Constitution**: Article 5 (Build small, combine small)

## Read More (Articles on the Author's note)

- [①神を僭称するな💢②束ねるな💢](https://note.com/kisaburo_y/n/nb363480df169)
- [ヒトよ、束ね欲に抗え💢！](https://note.com/kisaburo_y/n/na996ba94be94)
- [人類史は「束ね相」から「解き相」へ](https://note.com/kisaburo_y/n/n34a6375358cd)
- [「共通化」という病 ― ビルド＆スクラップのすすめ](https://note.com/kisaburo_y/n/n40d5c46dcbcd)
- [「似て非なるもの」をひとつの仕組みに押し込めてはいけない](https://note.com/kisaburo_y/n/nfbfdc5e58a7e)
- [責務分界は「損して得取れ」である ― なぜMicrosoftもTwitterも境界を壊すのか](https://note.com/kisaburo_y/n/nf581fef83b38)
- [責任を分けるな、責務を分けろ](https://note.com/kisaburo_y/n/n5cf1e11cf484)
- [設計するな💢 権限と責務を示せ💢](https://note.com/kisaburo_y/n/n7c9cb74e5c20)
- [UNIXとは何か？](https://note.com/kisaburo_y/n/n715680727885)
