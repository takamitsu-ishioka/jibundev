[日本語](09_security.md)

# Chapter 9: Don't Own Anything Worth Protecting ―― Security

**Conclusion: Before you try to protect things, reduce what you have to protect. What you don't have can't be stolen.**

## Attackers Go After What Pays Off

Attackers also weigh effort against reward. They go after targets where the reward is large and the effort is small. So the defender's strategy is as follows.

1. **Don't own anything worth protecting.** Reduce the attacker's reward to zero.
2. **Avoid well-known patterns and build your own.** Keep attackers from reusing methods they have used elsewhere. However, don't build things that can't beat off-the-shelf products, such as cryptography or databases.
3. **Have multiple independent AIs look for holes in what you built.** Make up for having few users with the number of AI eyes (Chapter 7).

## A Real Example: The Key Stolen in 2 Minutes

Precedent 003 is the author's own failure.

The credentials of a cloud administrator were written directly inside a web server program. I cleaned this up together with an AI and moved them to a separate file called `.env`. Separating secrets from the program and putting them in `.env` is a well-known "good practice."

However, the place I moved it to was inside the web's public folder. On top of that, the key was for a feature that was no longer in use.

**Two minutes** after the move, an automated program that roams around searching for files named `.env` stole the key and took over the cloud.

This failure had three separate causes stacked on top of each other.

| Cause | Which principle it violated | If only this were fixed |
|---|---|---|
| Held a key that was no longer in use | 1 (don't own anything worth protecting) | There would have been no damage even if it were stolen |
| Placed it in the web's public folder | Wrong placement | Whatever the name, the risk of being found remains |
| Used the name `.env`, which everyone uses | 2 (avoid well-known patterns) | It only delays the time until it's found. Even if 2 minutes became several days, if the location is public, it will eventually be found |

The most effective is 1. If you don't have it, then wherever you put it and whatever you name it, there is nothing to steal. Changing the name (2) is no substitute for the other two.

And one more lesson. **Before tidying up, check what the original form was protecting.** The original location was a place where the contents could not be seen from the web. I silently removed that "fence whose reason was not written down."

## Protect What Must Be Protected. Don't Protect What Doesn't Need Protecting

The "approximation of sets" we saw in the Introduction is also a mistake on the defender's side. Because you can't tell the harmful thing (A) apart, you ban everything similar to it (B) wholesale. Then you end up protecting things that didn't need protecting, and the cost is covered by the labor of the people who use it.

The wider the scope of protection, the safer it is — that's not how it works. The basics are to identify what truly must be protected, and for everything else, not to hold it and not to lock it down.

## Practice in JibunDev

- Delete keys, data, and permissions you don't use.
- Passwords and keys are written into a file by the user themselves. The AI does not read that file.
- Don't put secrets in places that are made public.
- Right before publishing, check that no personal information or secrets are mixed in. If in doubt, ask.

The distribution of JibunDev itself was also decided based on this thinking. There was a plan to set up my own server for distribution and reading material, but owning a server increases what has to be protected. For now, both the installer and the introductory book (this book) are simply placed on GitHub.

---

**In the Constitution**: Six (Don't own anything worth protecting)
**Precedent**: [003 The Key Stolen in 2 Minutes](../precedents/003_leaked_key.en.md)

## Further reading (the author's articles on note, in Japanese)

- [常識に従ったら、二分後に鍵を盗まれた（笑）](https://note.com/kisaburo_y/n/n98e6a98ccad1)
- [いますぐ始められる、コスパ最高のサイバーセキュリティー](https://note.com/kisaburo_y/n/n07dff8a59b9d)
- [サイバーセキュリティは防疫のアナロジーで解け — 人類史は「非同期革命史」である](https://note.com/kisaburo_y/n/n4f173d02f585)
- [個人情報漏洩？騒ぎすぎ（笑）― 660万件の流出から考える、セキュリティ騒動の費用対効果と「危機感」の副作用](https://note.com/kisaburo_y/n/n349113764115)
- [認証なんか要らない。商売をしろ！（笑）](https://note.com/kisaburo_y/n/n4d544676ebd7)
- [セキュリティのプロが破られた。さて、どうする？](https://note.com/kisaburo_y/n/ncbcac42f11c4)
