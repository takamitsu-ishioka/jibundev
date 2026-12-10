[日本語](11_change_your_world.md)

# Chapter 11: Change Your Own World with JibunDev

**In short: JibunDev is a system that hands your way of thinking (the constitution), worked examples (precedents), and traces of your hesitations (exploration records) to an AI, and grows them together with you. On day one, it runs on Kisaburo Yamada's way of thinking. As you keep using it, it comes to run on yours.**

## Three Layers

| Layer | Contents | Analogy |
|---|---|---|
| Constitution | The way of thinking that underlies judgment | The basic law |
| Precedents | Records of applying that way of thinking to real problems | Court precedents |
| Exploration records | What you tried, what you chose, and what you discarded | A lab notebook |

With only a constitution, you can't tell how to act in a specific situation. With only precedents, you can't apply them to new situations. With both, the AI can think, "This request resembles that precedent" (see the comparison in Chapter 7).

## Don't Make Too Many Rules. Attach Conditions for Revisiting Them

Rules reduce effort later. But they also narrow the range of your thinking. The loss from options that became invisible because of a rule is never recorded in anyone's books.

> **Don't make a rule out of what you "can" do by rule. Make a rule only out of what you "have no choice but" to do by rule.**

And attach conditions for revisiting whatever you decide. For example, JibunDev has, for now, accepted a setting in which the AI proceeds with work without asking for permission (auto mode). The conditions for revisiting it are "if the default changes" and "if an accident happens on a customer's PC."

> **Rules change.**

## Learn by Breaking. Learn by Fixing.

> **Don't protect it. Break it and fix it.**

With JibunDev, you don't need to be afraid of breaking things. When something breaks, you investigate the cause together with the AI and fix it. In the process of fixing it, you come to understand how things work.

If you can't fix it, uninstall and reinstall, and the inside of JibunDev returns to its initial state (a clean install). Rebuilding is often faster than keeping an old setup alive. However, the files you created will be deleted, so keep anything important somewhere else as well. Also, things that broke outside JibunDev (files on the Windows side, or other Linux environments) will not be restored by reinstalling (see the Introduction).

## A Real Example: The Product Started Building Itself

This is the record of JibunDev's first day of development (2026-12-09).

- At 13:17, the first record (commit): the constitution, 5 precedents, and the installer.
- By evening, installation, login, and conversation worked on the author's PC.
- In the middle of testing, the AI inside JibunDev responded with a procedure for trying it out on a small scale to the author's passing idea: "It might be handy to have a mechanism that saves conversations and occasionally extracts a constitution and precedents from them."
- Furthermore, the AI inside JibunDev wrote a request for another AI that the author normally uses. The author just copied it and handed it over, and the organizing of the tools moved forward.
- At night, the author judged "the PoC was a great success." The day's records numbered 29.

**The product had started commissioning its own development.** The author says of that day, "productivity went up by two orders of magnitude" (the multiplier was not measured).

## Day One Is Kisaburo Yamada. Six Months Later, It's You

Right after installation, the AI in JibunDev runs on the author's constitution and precedents. It is, as the author himself puts it, "intensely Kisaburo Yamada-like."

But as you talk about your troubles, build tools together with the AI, and leave your important decisions and failures as precedents, the collection of precedents grows with your experience. The form of a precedent is always the same.

```
Problem → Premises → Candidates (adopted or rejected, with reasons) → Result → Norm
```

You may also rewrite the constitution. Six months from now, JibunDev should have become your own partner, running on your way of thinking.

---

**In the constitution**: Article 7 (Don't make too many rules), Article 8 (Keep records of exploration)

## Further reading (the author's articles on note, in Japanese)

- [JibunDev（自分デブ）——実行可能な哲学書](https://note.com/kisaburo_y/n/nf43432b8e619)
- [実況、これが本物の『バイブコーディング』だ！——69歳のプログラマーと2人のAI、商品開発から世界平和まで](https://note.com/kisaburo_y/n/n868be86acecd)
- [「共通化」という病 ― ビルド＆スクラップのすすめ](https://note.com/kisaburo_y/n/n40d5c46dcbcd)
- [哲学が先、規則は後](https://note.com/kisaburo_y/n/n82d92e77a994)
