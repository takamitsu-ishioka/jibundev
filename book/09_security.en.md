[日本語](09_security.md)

# Chapter 9: Own Nothing You Need to Protect ―― Security

**The bottom line: before you work on protecting things, reduce what you have to protect. What you don't hold can't be stolen.**

## Attackers Go After What Pays Off

Attackers also weigh effort against reward. They go after the targets where the reward is large and the effort is small. So the defender's strategy is this:

1. **Own nothing worth protecting.** Reduce the reward for an attack to zero.
2. **Avoid well-known patterns and build your own.** Make sure attackers can't reuse the techniques they have used elsewhere. However, don't build things that can't beat off-the-shelf products, such as cryptography or databases.
3. **Have several independent AIs look for the holes in what you build yourself.** Since few people use your code, make up for it with the number of AI eyes on it (Chapter 7).

## A real example: a key stolen in 2 minutes

Case 003 is the author's own failure.

The cloud administrator's key was written directly inside the web server's program. Together with the AI, I cleaned this up and moved it into a separate file called `.env`. Keeping secrets apart from the program and placing them in `.env` is a well-known "good practice."

The problem was that the place I had moved it to was inside the web server's public folder. On top of that, the key was for a feature I was no longer even using.

**Two minutes after** I moved it, an automated program that scans around looking for files named `.env` stole the key and took over my cloud account.

This failure came from three separate causes stacking on top of each other.

| Cause | Principle violated | If only this one were fixed |
|---|---|---|
| Was holding a key it wasn't using | 1 (own nothing you need to protect) | Even if it had been stolen, there would have been no damage |
| Placed in a public web folder | Wrong place to keep it | Whatever it is named, the risk of being found remains |
| It was named `.env`, the name everyone uses | 2 (avoid well-known patterns) | It only delays how long it takes to be found. Even if 2 minutes becomes a few days, if the location is public, it will be found sooner or later |

Number 1 is the one that works best. If you don't hold the key at all, it doesn't matter where you put it or what you name it, because there is nothing to steal. Changing the name (2) is no substitute for the other two.

And here is one more lesson. **Before you tidy something up, check what its original form was protecting.** The original location was a place where the contents could not be seen from the web. Without saying a word, you had removed that "fence with no explanation attached."

## A Real Example: Once I Connected Them, I Saw What I Needed to Protect

The author wanted to stop carrying files by hand between an old Windows 7 PC and the AI, so the author built an entry point for passing them back and forth. But once it was connected, files containing forgotten keys and passwords turned out to be sitting right next to it.

So the author did more than make the entry point sturdier, and deleted the things no longer in use. Even an old PC with weak defenses has nothing to steal if it holds no secrets.

I've summarized how I think about connecting your own PC, smartphone, and AI in [JibunNet (My Own Net)](../docs/jibunnet.en.md).

## Protect what needs protecting. Don't protect what doesn't need it.

The "approximation of sets" we saw in the prologue is also a mistake made by those who protect. Because they can't tell the harmful thing (A) apart, they ban the similar thing (B) wholesale. As a result, they end up protecting even what never needed protecting, and the effort that requires is made up for by the labor of the people who use the system.

The wider the range you protect, the safer you are—that is not how it works. The basic principle is to identify what truly needs protecting, and for everything else, don't hold it and don't lock it down.

## Putting It into Practice in JibunDev

- Delete any keys, data, and permissions you don't use.
- You write passwords and keys into a file yourself. The AI never reads that file.
- Never put secrets anywhere they could be made public.
- Right before publishing, check that no personal information or secrets have slipped in. If in doubt, ask.

I decided how to distribute JibunDev itself based on this same idea. I considered setting up my own server for distribution and for the reading material, but owning a server means having more to protect. For now, both the installer and the introductory guide (this book) are simply hosted on GitHub.

---

**In the Constitution**: Article 6 (Own nothing you need to protect)
**Precedents**: [003 The Key Stolen in 2 Minutes](../precedents/003_leaked_key.en.md), [007 Notice Mistakes Right Away](../precedents/007_notice_mistakes.en.md)

## Further reading (the author's articles on note, in Japanese)

- [I followed common sense, and two minutes later my key was stolen (lol)](https://note.com/kisaburo_y/n/n98e6a98ccad1)
- [Cybersecurity You Can Start Right Now, with the Best Cost-Performance](https://note.com/kisaburo_y/n/n07dff8a59b9d)
- [Solve Cybersecurity with an Analogy to Epidemic Prevention — Human History Is a "History of Asynchronous Revolutions"](https://note.com/kisaburo_y/n/n4f173d02f585)
- [Personal Data Leaks? You're Overreacting (lol) ― Considering the Cost-Effectiveness of Security Uproars and the Side Effects of "Alarmism" Through a Leak of 6.6 Million Records](https://note.com/kisaburo_y/n/n349113764115)
- [You don't need authentication. Go do business! (lol)](https://note.com/kisaburo_y/n/n4d544676ebd7)
- [Even the security pros got breached. So, what do you do?](https://note.com/kisaburo_y/n/ncbcac42f11c4)
