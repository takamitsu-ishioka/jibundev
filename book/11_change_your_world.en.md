[日本語](11_change_your_world.md)

# Chapter 11: Change Your World with JibunDev

**Conclusion: JibunDev is a system in which you give the AI your way of thinking (the constitution), concrete examples (precedents), and the traces of your hesitation (records of exploration), and then grow it together with you. On day one, it runs on Kisaburo Yamada's way of thinking. As you keep using it, it comes to run on your way of thinking.**

## Three Layers

| Layer | Contents | Analogy |
|---|---|---|
| Constitution | The way of thinking that forms the basis of judgment | The basic principles of the law |
| Precedents | A record of applying the way of thinking to actual problems | Court precedents |
| A record of exploration | What was tried, what was chosen, and what was discarded | Lab notebook |

With the constitution alone, you can't tell how to act in a specific situation. With case precedents alone, you can't apply them to a new situation. With both, the AI can think, "This request is similar to that precedent" (see the comparison in Chapter 7).

## Don't make too many rules. Attach conditions for reviewing them.

Rules reduce effort later on. But they also narrow the range of what you think about. The loss from options that a rule has made invisible doesn't show up in anyone's books.

> **Don't make a rule out of something you merely "can" make a rule. Make a rule only of what you have no choice but to make a rule.**

And for whatever you decide, attach a condition for reviewing it. For example, JibunDev has accepted, for now, the setting that lets the AI proceed with its work without asking for permission (auto mode). The conditions for reviewing it are "if the default changes" and "if an incident occurs on a customer's PC."

> **Rules change.**

## Break it to learn. Fix it to learn.

> **Don't protect it. Break it and fix it.**

With JibunDev, you don't need to be afraid of breaking things. When something breaks, you work with AI to investigate the cause and fix it. Through the process of fixing it, you come to understand how things work.

If you can't fix it, you can uninstall and reinstall, and the inside of JibunDev returns to its initial state (a clean install). Rebuilding is often faster than keeping an old setup alive. However, the files you created will be deleted, so keep anything important somewhere else as well. Also, anything broken outside JibunDev (files on the Windows side, or other Linux environments) won't be restored by reinstalling (Prologue).

## Real-world example: the product started building itself

This is a record of the first day of JibunDev's development (2026-12-09).

- The first record (commit) was made at 13:17: the constitution, five precedents, and the installer.
- By evening, installation, login, and conversation were all working on the author's PC.
- Partway through testing, the AI inside JibunDev responded to the author's passing idea—"it might be handy to have a mechanism that saves conversations and occasionally extracts a constitution and case precedents from them"—with steps for trying it out on a small scale.
- Furthermore, JibunDev's AI wrote a request for another AI that the author usually uses. All the author had to do was copy it and hand it over, and the tidying up of the tools moved forward.
- That night, the author judged the PoC "a great success." The records for that day numbered 29.

**The product started commissioning its own development.** The author described that day as "productivity went up by an order of magnitude" (the multiplier was not measured).

## On day one, it was Kisaburo Yamada. Six months later, it's you.

Right after you install JibunDev, the AI runs on the author's constitution and case precedents. The author himself says it's "intensely Kisaburo Yamada-like."

But as you talk about your troubles, build tools together with the AI, and keep your important decisions and failures as case precedents, your collection of precedents grows from your own experience. The form of a precedent is always the same.

```
Problem → Premises → Candidates (adopted or rejected, with reasons) → Result → Norm
```

You're free to rewrite the constitution too. Six months from now, JibunDev should have become your partner, one that runs on the way you think.

---

**In the constitution**: Seven (don't create too many rules), Eight (keep a record of your explorations)

## Further reading (the author's articles on note, in Japanese)

- [JibunDev (JibunDev)——Executable Philosophy](https://note.com/kisaburo_y/n/nf43432b8e619)
- [Live Report: This Is Real "Vibe Coding"! — A 69-Year-Old Programmer and Two AIs, from Product Development to World Peace](https://note.com/kisaburo_y/n/n868be86acecd)
- [The "Commonization" Disease ― A Case for Build and Scrap](https://note.com/kisaburo_y/n/n40d5c46dcbcd)
- [Philosophy First, Rules Later](https://note.com/kisaburo_y/n/n82d92e77a994)
