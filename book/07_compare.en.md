[日本語](07_compare.md)

# Chapter 7: Don't Judge, Compare — Don't Look for the Right Answer, Just Try

**Conclusion: Rather than deciding the right answer in advance and grading against it, it is more reliable to compare two things built independently and investigate only where they differ. And rather than overthinking, try it first.**

## A yardstick is only a shadow of reality

The numbers that measure the quality of work (KPIs) are a shadow of reality seen from one direction. Many things are lost in a shadow.

Moreover, once a number becomes the target, people get good at raising the number and drift away from the original purpose (Goodhart's law).

## Don't judge. Watch for convergence.

The author recommends a different way of checking.

> **Don't judge. Converge.**
> **Don't judge. Compare.**

Build two things independently for the same purpose.

- If the two produce the same result, adopt it for the time being.
- If they produce different results, the human investigates only the parts that differ.

The human does not need to verify the whole system. Looking only at the differences is enough.

However, **agreement is not proof of correctness.** If both rest on the same wrong assumption, they will produce the same wrong answer. That is why it says "for the time being" in "adopt for the time being." Even for things that agreed, if a different result appears later, doubt them again immediately.

The more differently the two are built, the more effective this becomes. Changing the person or the language is not enough. If you change the way of thinking itself (for example, how the procedure is written), the way of making mistakes also changes, so it becomes less likely that both make the same mistake. The effort of building independently is spent to reduce this "common mistake."

And one more thing. **Don't have the same AI judge the AI's output.** Have a fixed procedure (a program) do the comparing and tallying.

## A real example: before and after having it read the case precedents

In developing JibunDev, I also used this way of comparing. I put the same consultation (an editor's "I can't get hold of a writer") to two versions of JibunDev.

| | Version that does not always read the list of precedents | Version that always reads them |
|---|---|---|
| Precedents | Read them only when prompted | Read 3 precedents on its own before answering |
| Answer | Ways to reduce meetings and coordination | Look for information that avoids having to ask the person directly |

Each comparison was done only once, so we still don't know whether it will turn out this way every time. Even so, putting the two side by side showed the difference more clearly than grading "which is right" with a single yardstick.

## Today's induction over yesterday's deduction

> **Today's induction over yesterday's deduction.** (Or: **Precedent over legal principle.**)

Observing what happened today is usually more reliable than piling up reasoning in your head. This is why JibunDev has not only a constitution (reasoning) but also a collection of precedents (what happened).

## Just try it (Yatteminahare)

Trying things has become cheap. Having an AI write 10 drafts costs almost nothing. That is why JibunDev's AI is allowed to go ahead and build, without asking, any prototype that breaks nothing.

When in doubt, make two and compare them. Rather than overthinking, do a thousand-ball fielding drill (senbon knock).

---

**In the constitution**: Article 4 (Don't judge, compare), Article 2 (Actively do work that is only trying things out)

## Read more (the author's note articles)

- [KPIから収束性へ ― 独立実装比較によるシステム検証の提案](https://note.com/kisaburo_y/n/nddf7d3ccdd18)
- [ヒトを裁くな💢 命題をつなげ💢](https://note.com/kisaburo_y/n/ncc7f5ccf3e82)
- [人類の知性は収束するか？](https://note.com/kisaburo_y/n/nce3cb81686fb)
- [クリシンの本質は「やってみなはれ」だった（笑）](https://note.com/kisaburo_y/n/n3d2572553ee7)
- [AI時代の知的生産は「千本ノック」である](https://note.com/kisaburo_y/n/n86b513b1f6c4)
- [演繹強者が「自分は探索強者」と誤認するメカニズム](https://note.com/kisaburo_y/n/na1daf15a822d)
- [本を読むな。本を読め。 ― 鳥井信治郎、本田宗一郎、山田喜三郎(笑)](https://note.com/kisaburo_y/n/nec84eb50eafe)
