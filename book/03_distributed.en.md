[日本語](03_distributed.md)

# Chapter 3: Distributed ―― Don't Bundle

**Conclusion: Keep separate things separate. If you're tempted to bundle them for convenience, don't. Write down the steps for combining them instead.**

## The Sickness of the Urge to Bundle

Humans have a habit of wanting to merge similar things into one. One point of contact, one button, one system. At the moment you bundle them, it looks convenient.

But when you bundle different things into one, the following happens.

- When you want to change one, you end up dragging the other along with it.
- When one breaks, both become unusable.
- People who want to use only one of them can't use it.

## Real-world example: I bundled the terminal and the AI together, and lost the terminal I type into by hand

On the first day of JibunDev's development (2026-12-09), I set things up so that double-clicking the desktop icon opened a terminal (a screen for operating a computer with text) and started the AI (Claude Code) right away. It looked convenient.

However, the author soon noticed: "I have no terminal for manual use." The AI had taken over the terminal, leaving no place to type commands by hand.

The author's point was this.

> We make it explicit that the terminal and claude are separate pieces of software. To do that, we don't "bundle" the terminal and claude together in the first place.

In the current JibunDev, the icon only opens a terminal. To start the AI, you type `claude_launch.sh today` inside the terminal. The two entry points stay separate, and how to combine them is written as a one-line guide.

Even AI can succumb to the urge to bundle things together. That's why this is worth writing down as a rule.

## Don't unify what you merely "can" unify.

> **Don't unify what you merely "can" unify. Unify what you have "no choice but" to unify.**

A component merged into one just because the parts look alike ends up full of forced branches once the differences show up. If you cram things that are "similar but not the same" into a single mechanism, the steps (Chapter 1) get hidden inside it.

This idea applies to time as well.

- Data kept "just in case we use it someday"
- Keys with no expiration
- Permissions that are always open
- Mechanisms built for the future that aren't needed now

These are cases where "now" and "the future" share the same thing, a unification along the time axis. They come from "doing nothing", from not having deleted something, so they are hard to notice (in Chapter 9, we'll look at a real example of this being stolen).

> **Share only where you have no choice but to share, and only for as long as you have no choice but to share.**

## Build small, and combine small pieces

The UNIX operating system, which was born 50 years ago, has this kind of philosophy.

> Let each tool do only one job. Accomplish big jobs by combining small tools.

The tools in JibunDev work this way too. The tool that lists conversations, the tool that pins down a single conversation, and the tool that writes a conversation out as text are all separate. The big job of "open today's conversation" is accomplished by combining them.

Small tools are easy to understand, easy to fix, and easy to replace. If one breaks, the others keep working.

---

**In the Constitution**: Article 5 (Build small, and combine small pieces)

## Further reading (the author's articles on note, in Japanese)

- [①Don't presume to play God 💢 ②Don't bundle 💢](https://note.com/kisaburo_y/n/nb363480df169)
- [People, resist the urge to bundle 💢!](https://note.com/kisaburo_y/n/na996ba94be94)
- [Human history has moved from the "bundling phase" to the "unbundling phase"](https://note.com/kisaburo_y/n/n34a6375358cd)
- [The "Standardization" Disease ― The Case for Build and Scrap](https://note.com/kisaburo_y/n/n40d5c46dcbcd)
- [Don't Force "Similar but Different" Things into a Single Mechanism](https://note.com/kisaburo_y/n/nfbfdc5e58a7e)
- [Responsibility Boundaries Are About "Taking a Loss to Make a Gain" ― Why Both Microsoft and Twitter Break Their Boundaries](https://note.com/kisaburo_y/n/nf581fef83b38)
- [Don't Divide Liability, Divide Responsibilities](https://note.com/kisaburo_y/n/n5cf1e11cf484)
- [Don't Design It 💢 Show the Authority and Responsibilities 💢](https://note.com/kisaburo_y/n/n7c9cb74e5c20)
- [What Is UNIX?](https://note.com/kisaburo_y/n/n715680727885)
