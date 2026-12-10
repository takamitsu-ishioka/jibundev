[日本語](09_security.md)

# Chapter 9: Own Nothing Worth Protecting ―― Security

**Conclusion: Before you make an effort to protect things, reduce what there is to protect. What you don't have can't be stolen.**

## Attackers go after whatever is worth their effort

Attackers also weigh effort against reward. They go after the targets where the reward is large and the effort is small. So the defender's strategy is this:

1. **Own nothing worth protecting.** Reduce the reward of an attack to zero.
2. **Avoid well-known patterns and build your own.** Make sure attackers can't reuse tricks that worked elsewhere. But don't build things that can't beat off-the-shelf products, such as cryptography or databases.
3. **Have multiple independent AIs look for the holes in your own custom code.** Make up for having fewer users with more AI eyes (Chapter 7).

## Real-world example: the key that was stolen in 2 minutes

Case 003 is the author's own failure.

The Web server's program had the cloud administrator's key written directly inside it. I tidied this up together with the AI and moved it into a separate file called `.env`. Separating secrets from the program and putting them in `.env` is a well-known "good practice."

However, the place I moved it to was inside the Web public folder. On top of that, the key was for a feature I was no longer using.

**2 minutes** after I moved it, an automated program that scans for the name `.env` stole the key and took over the cloud account.

There were three separate causes behind this failure, and they overlapped.

| Cause | Which principle it violated | If you fixed only that |
|---|---|---|
| I held a key I wasn't using | 1 (Own nothing worth protecting) | Even when it was stolen, it caused no damage |
| I placed it in a public folder on the web | A mistake in where it was stored | Whatever the name, the risk of it being found remains |
| It was named `.env`, which everyone uses | 2 (avoid well-known patterns) | It only delays discovery. Even if 2 minutes becomes a few days, if the storage location is public, it will be found eventually |

The most effective one is 1. If you don't have the key, there is nothing to steal, no matter where you put it or what you name it. Renaming it (2) is no substitute for the other two.

And one more lesson: **before you tidy up, check what the original layout was protecting.** The original location was a place where the contents could not be seen from the web. Without saying a word, you tore down that "fence with no stated reason."

## Protect what needs protecting. Don't protect what doesn't need it.

The "set approximation" we saw in the prologue is also a mistake made by those who do the protecting. They can't tell the harmful thing (A) apart, so they ban the whole group of similar things (B). That ends up protecting things that never needed protecting, and the cost of that effort is covered by the labor of the people who use the system.

The wider the range you protect, the safer you are. That isn't true. The basic approach is to identify what truly needs protecting, and not to hold or lock up anything else.

## Practice in JibunDev

- Delete any keys, data, and permissions you don't use.
- Users write passwords and keys into a file themselves. The AI does not read that file.
- Don't put secrets in places where they can be made public.
- Right before publishing, check that no personal information or secrets have been mixed in. If in doubt, ask.

We decided how to distribute JibunDev based on this same idea. There was a proposal to set up our own server for distribution and for the reading material, but owning a server means having more things to protect. For now, both the installer and the introductory book (this book) are simply hosted on GitHub.

---

**In the Constitution**: Six (Own nothing worth protecting)
**Precedents**: [003 The Key Stolen in 2 Minutes](../precedents/003_leaked_key.en.md)

## Further reading (the author's articles on note, in Japanese)

- [I followed common sense, and two minutes later my key was stolen (lol)](https://note.com/kisaburo_y/n/n98e6a98ccad1)
- [Cyber security with the best cost performance, which you can start right now](https://note.com/kisaburo_y/n/n07dff8a59b9d)
- [Solve Cybersecurity with an Analogy to Epidemic Prevention — Human History Is a "History of Asynchronous Revolutions"](https://note.com/kisaburo_y/n/n4f173d02f585)
- [Personal data leak? You're overreacting (lol) ― Thinking about the 6.6 million leaked records: the cost-effectiveness of security uproars and the side effects of "a sense of crisis"](https://note.com/kisaburo_y/n/n349113764115)
- [You don't need authentication. Just do business! (lol)](https://note.com/kisaburo_y/n/n4d544676ebd7)
- [The security pros got breached. So, what now?](https://note.com/kisaburo_y/n/ncbcac42f11c4)
