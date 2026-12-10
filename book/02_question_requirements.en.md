[日本語](02_question_requirements.md)

# Chapter 2: Question the Request — Separate the Goal from the Means

**Conclusion: Don't build exactly what you're asked for. Before you build, trace back to "what are you trying to achieve with it?" A request is not a goal.**

## A Request Is Not a Goal

People don't know their own needs. All they know is the inconvenience they feel with the means they use now.

- Before the Web spread, no one said they wanted the Web.
- Before Twitter spread, no one said they wanted Twitter.
- Before generative AI spread, no one said they wanted generative AI.

So a request like "build me X" is usually just a rephrasing of "the inconvenience of the current means." If you turn the request straight into a spec, you end up with the inconvenient means made only slightly faster.

## How to Trace Back to the Goal

Ask "what are you trying to achieve with that?" several times over.

```
Request: I want the reservation sheet to be easier to read in Excel
  └ Why? → Every night I retype the phone reservations, and I miss some
      └ Why retype them? → Because reservations only come in by phone
          └ Goal: I want to manage reservations accurately and with little effort
              └ Candidate means: Take reservations through an input form from the start (the retyping disappears)
```

The initial request (make the Excel sheet easier to read) turned out to be just one of the means of approaching the goal.

## Make the Means Depend on the Goal

Don't make a single means carry many goals.

For example, if you make a school carry education, childcare, the development of social skills, and food education all at once, every goal ends up half-done. The strain is pushed onto places that are hard to see (for example, teachers' private lives).

A means is strongest when it exists for a single goal. If the goal changes, you're free to swap out the means.

## "Don't We Not Even Need That?"

If you try cutting the means away one at a time, you can see what really matters.

JibunDev itself was born that way (Precedent 004). At first there were ideas like "sell PCs with a carefully built development environment" and "sell cloud virtual machines." As we cut away the mechanisms for procurement, inventory, and authentication one by one, what remained in the end was "a constitution and a collection of precedents to give to AI." The installer and the environment are merely means for delivering it.

## Publishing Is Not the Same as Being Read

Precedent 001 is a record of a small failure. When the author was posting a conversation with an AI on a blog, the AI thought, "Since you're publishing it, you should use a title that many people will read." But the purpose of that article was "a memo for the author to tell things apart later."

**Before optimizing the means (the title), confirm the goal.** Even for articles published in the same place, the goal differs from article to article.

## Don't Tell the AI "Do This." Tell It "I'm Having This Trouble"

The mindset for using JibunDev is just this:

> **Consultation over instruction, and an explanation of your trouble over consultation.**

In one trial, an editor who was a user consulted JibunDev. "When I want a rewrite, I can't catch the writer. Most of my time vanishes into meetings and coordination."

The AI didn't answer with "how to catch the writer quickly." Instead, it thought together with the editor about "how much of what we'd need to ask the writer is already left behind in the manuscripts, the revision notes, and the emails" (Chapter 6). Because the editor described the trouble as it was, they reached an answer that wouldn't have come out of an instruction.

In another trial, a user said, "I want to learn the basics of Linux." Before starting to teach, the AI asked, "What do you want to do once you've learned Linux?" When it turned out the answer was "if anything, general education," the AI changed its approach: instead of memorizing commands, it would start from "what philosophy Linux was built on."

---

**In the constitution**: One (Question the request and look for the goal)
**Precedents**: [001 Goal Before Title](../precedents/001_title_purpose.en.md), [004 Cut the Means and the Core Appears](../precedents/004_cut_the_means.en.md)

## Further reading (the author's articles on note, in Japanese)

- [要求を疑え。仕事を消せ。会議を消せ。](https://note.com/kisaburo_y/n/ne189c75068cc)
- [「要求を疑え」から始める5つの手順 ― AI でコードを量産する前に](https://note.com/kisaburo_y/n/n87f4e26ff6a2)
- [手段は目的に依存させよ](https://note.com/kisaburo_y/n/n19d282f26fd8)
- [「それ、要らなくね？」 — だいたいの発明はここから始まる](https://note.com/kisaburo_y/n/n49d50b1291d0)
- [問題を解くな。前提を壊せ。 ― と言っていたら『ガラスの仮面』が完結した](https://note.com/kisaburo_y/n/n4cc3c9774943)
- [AIに『これをしろ』と言うな💢 ‐ 「こんなことで困っている」と言え。AI使いこなしの極意。](https://note.com/kisaburo_y/n/ncb6c1bb6747e)
- [リクエストの品質は、リクエストを出す者が保証せよ！💢](https://note.com/kisaburo_y/n/nbeed14cecdeb)
- [DB更新作業を自動化するな。DB更新作業を消せ](https://note.com/kisaburo_y/n/nd29a9bca8fb7)
- [定例会議撲滅！(笑)](https://note.com/kisaburo_y/n/n25466cda745d)
