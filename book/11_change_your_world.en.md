[日本語](11_change_your_world.md)

# Chapter 11: Change Your World with JibunDev

**In short: JibunDev is a system that hands the AI your way of thinking (the constitution), worked examples (precedents), and traces of your hesitation (exploration records), and grows together with you. On day one, it runs on Yamada Kisaburo's way of thinking. As you keep using it, it comes to run on yours.**

## Three Layers

| Layer | Contents | Analogy |
|---|---|---|
| Constitution | The mindset that forms the foundation for judgment | The basics of law |
| Precedent | A record of applying the way of thinking to actual problems | Court precedents |
| A record of exploration | What was tried, what was chosen, and what was discarded | Lab notebook |

A constitution alone doesn't tell you how to act in a specific situation. Precedents alone can't be applied to new situations. With both, the AI can reason, "This request resembles that precedent" (see the comparison in Chapter 7).

## Don't create too many rules. Attach conditions for revisiting them.

Rules reduce the work you have to do later. But they also narrow the range of what you think about. The loss from the options that a rule has hidden from view never shows up in anyone's books.

> **Don't make something a rule just because you can. Make a rule only of what you have no choice but to make a rule.**

And attach a condition for revisiting whatever you decide. For example, JibunDev has accepted, for now, a setting (auto mode) in which the AI proceeds with its work without asking for permission. The conditions for revisiting that decision are "if the default changes" and "if an accident occurs on a customer's PC."

> **Rules change.**

## Break things and learn. Fix things and learn.

> **Don't protect it. Break it, then fix it.**

With JibunDev, you don't need to be afraid of breaking things. When something breaks, you work with the AI to find the cause and fix it. In the process of fixing it, you come to understand how it works.

If you can't fix it, uninstall and reinstall, and everything inside JibunDev returns to its initial state (a clean install). Rebuilding is often faster than keeping an old setup alive. However, files you created will be deleted, so keep copies of anything important somewhere else. Also, reinstalling won't restore anything that broke outside JibunDev (files on the Windows side, or other Linux environments) (Prologue).

## A Real Example: The Product Started Building Itself

This is a record of JibunDev's first day of development (2026-12-09).

- At 13:17, the first record (commit): the constitution, five precedents, and the installer.
- By evening, installation, login, and conversation were all working on the author's PC.
- In the middle of testing, the author had an idea: it might be handy to have a mechanism that saves conversations and occasionally extracts a constitution and case precedents from them. The AI inside JibunDev responded with a small, step-by-step way to try it out.
- JibunDev's AI then went further and wrote a request for a different AI that the author normally uses. All the author had to do was copy it and hand it over, and the tidying up of the tools moved forward.
- That night, the author judged the PoC "a great success." The records for that day numbered 29.

**The product began commissioning its own development.** The author says that day made their productivity "go up by two orders of magnitude" (the actual multiplier was not measured).

## Day one: Kisaburo Yamada. Six months later: you.

Right after you install JibunDev, the AI runs on the author's constitution and precedents. It is so "intensely Kisaburo Yamada" that the author himself says so.

But as you talk through your troubles, build tools together with the AI, and keep your important decisions and failures on record as precedents, your collection of precedents grows with your own experience. The form of a case is always the same.

```
Problem → Premises → Candidates (adopted or rejected, with reasons) → Result → Norm
```

You are free to rewrite the constitution, too. Six months from now, JibunDev should be your own partner, running on the way you think.

> **The LifeLog is the path you have taken.** What you considered, what you chose and what you gave up stay on record as a tree. Giving something up is not a failure. You found out that one of the things you believed was wrong. Each time you do, your world model changes.

![LifeLog diagram. Time runs from left to right, with one onion at each of three moments. The path joining the onions is the LifeLog. A branch whose premise broke is a dead end, and the path goes on another way from the fork. Beyond the present you are options not tried yet](../docs/life_log.en.svg)

The onion in the diagram is the four layers of JibunDev, with the world model at the core (from the inside: world model, LLint, Ghost, PLATON).

---

**In the constitution**: Seven (don't make too many rules), Eight (keep a record of your exploration)

## Further reading (the author's articles on note, in Japanese)

- [JibunDev: A Philosophy Book You Can Run](https://note.com/kisaburo_y/n/nf43432b8e619)
- [Live Report: This Is Real "Vibe Coding"! A 69-Year-Old Programmer and Two AIs, from Product Development to World Peace](https://note.com/kisaburo_y/n/n868be86acecd)
- [The "Standardization" Disease: A Case for Build and Scrap](https://note.com/kisaburo_y/n/n40d5c46dcbcd)
- [Philosophy first, rules later](https://note.com/kisaburo_y/n/n82d92e77a994)
