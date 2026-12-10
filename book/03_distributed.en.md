[日本語](03_distributed.md)

# Chapter 3: Distributed ―― Don't Bundle

**The conclusion: keep separate things separate. If you are tempted to bundle them for convenience, don't bundle them; instead, write down the steps for combining them.**

## The Disease of Wanting to Bundle

Humans have a habit of wanting to merge similar things into one: one point of contact, one button, one system. In the moment, bundling looks convenient.

But when you bundle different things into one, the following happens.

- When you want to change one, you end up dragging the other along with it.
- When one breaks, both become unusable.
- People who only want to use one of them can no longer use it.

## A real example: bundling the terminal and the AI, and losing the terminal I type into by hand

This happened on the first day of JibunDev's development (2026-12-09). I set it up so that double-clicking an icon on the desktop would open a terminal (a screen where you operate the computer with text) and start the AI (Claude Code) right away. It looked convenient.

But the author noticed right away: "I don't have a terminal of my own to type into." The AI had taken over the terminal, leaving no place where the author could type commands by hand.

The author's point was this.

> Make it explicit that the terminal and claude are separate pieces of software. To do that, we don't "bundle" the terminal and claude in the first place.

In the current JibunDev, the icon only opens a terminal. To start the AI, you type `claude_launch.sh today` inside that terminal. The two entry points remain separate, and how to combine them is written as a single line of guidance.

Even an AI can give in to the urge to bundle things together. That is why this is worth writing down as a rule.

## Don't unify something just because you "can"

> **Don't unify what you "can" unify. Unify what you "have no choice but" to unify.**

A component merged into one because the parts look alike ends up full of forced branches once the differences show up. When you cram things that are "similar but not the same" into a single mechanism, the steps (Chapter 1) get hidden inside it.

This idea applies to time as well.

- Data you keep "just in case you use it someday"
- Keys with no expiration
- Permissions that are always open
- Future-proofing mechanisms you don't need now

These share the same thing between "now" and "the future," a kind of unification along the time axis. Because they arise from "doing nothing," from simply not deleting something, they are easy to miss (in Chapter 9, we'll look at a real example of this being stolen).

> **Share only where you have no choice but to share, and only for as long as you have no choice but to share.**

## Build small, and combine small

The UNIX operating system, which was born 50 years ago, embodies the following philosophy.

> Each tool should do just one job. Big jobs are accomplished by combining small tools.

JibunDev's tools work this way too. The tool that lists conversations, the tool that identifies a single conversation, and the tool that writes a conversation out as text are all separate. The big job of "opening today's conversation" is accomplished by combining them.

Small tools are easy to understand, easy to fix, and easy to replace. If one breaks, the others keep working.

---

**In the Constitution**: Article 5 (Build small, and combine small)

## Further reading (the author's articles on note, in Japanese)

- [①Thou shalt not presume to be God 💢 ②Thou shalt not bundle 💢](https://note.com/kisaburo_y/n/nb363480df169)
- [Humans, resist the urge to bundle 💢!](https://note.com/kisaburo_y/n/na996ba94be94)
- [Human history moves from the "bundling phase" to the "unbundling phase"](https://note.com/kisaburo_y/n/n34a6375358cd)
- [The Disease Called "Commonization": A Case for Build and Scrap](https://note.com/kisaburo_y/n/n40d5c46dcbcd)
- [Don't force things that look alike but aren't into a single mechanism](https://note.com/kisaburo_y/n/nfbfdc5e58a7e)
- [Dividing Responsibilities Means "Taking a Loss to Come Out Ahead" ― Why Both Microsoft and Twitter Break Down Their Boundaries](https://note.com/kisaburo_y/n/nf581fef83b38)
- [Don't Divide Blame; Divide Duties](https://note.com/kisaburo_y/n/n5cf1e11cf484)
- [Don't Design 💢 Show Your Authority and Responsibilities 💢](https://note.com/kisaburo_y/n/n7c9cb74e5c20)
- [What is UNIX?](https://note.com/kisaburo_y/n/n715680727885)
