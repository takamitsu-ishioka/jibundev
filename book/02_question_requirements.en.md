[日本語](02_question_requirements.md)

# Chapter 2: Question the Requirements ―― Separate Purpose from Means

**Conclusion: Don't build exactly what you're asked for. Before you build, trace back to "what are they trying to achieve with it?" A request is not a purpose.**

## A request is not a purpose

People don't know their own needs. All they know is the inconvenience they feel with the means they're using now.

- Before the Web spread, nobody said they wanted the Web.
- Before Twitter spread, nobody said they wanted Twitter.
- Before generative AI spread, nobody said they wanted generative AI.

So a request like "build me X" is usually just a restatement of "the inconvenience of my current means." If you turn the request straight into a spec, you end up with the inconvenient means made only slightly faster.

## Tracing the Path to the Purpose

"What are you trying to achieve with that?" Ask this several times in a row.

```
Request: I want the reservation sheet to be easier to read in Excel
  └ Why? → Every night I retype the phone reservations, and I miss some
      └ Why retype them? → Because reservations only come in by phone
          └ Goal: I want to manage reservations accurately and with little effort
              └ Candidate means: Take reservations through an input form from the start (the retyping disappears)
```

The first request (making the Excel file easier to read) turned out to be only one of several means of getting closer to the purpose.

## Make the means depend on the purpose

Please don't make one means carry many purposes.

For example, if you make a school responsible for education, childcare, building social skills, and food education all at once, every one of those purposes ends up half-done. The strain gets pushed into places that are hard to see (for example, the teachers' private lives).

A means is strongest when it serves a single purpose. When the purpose changes, you are free to replace the means.

## "Don't you think we don't need that?"

If you cut the means one at a time, you can see what really matters.

JibunDev itself was born that way (Case 004). At first, there were ideas such as "sell PCs with a fully built development environment" and "sell cloud virtual machines." As we cut away procurement, inventory, and authentication mechanisms one by one, what remained in the end was "a constitution and a collection of case precedents to give to AI." The installer and the environment are merely means of delivering it.

## Publishing something and getting people to read it are two different things.

Case 001 is a record of a small failure. When the author posted a conversation with the AI on a blog, the AI thought, "Since it's going to be published, it should have a title that many people will read." But the purpose of that article was "a memo so I could tell things apart later."

**Before optimizing the means (the title), confirm the purpose.** Even for articles published in the same place, the purpose differs from one article to the next.

## Don't tell the AI "do this." Tell it "here's the problem I'm having."

The only mindset you need when using JibunDev is this.

> **Consultation over instructions, and an explanation of your problem over consultation.**

In one trial, a user who was an editor consulted JibunDev. "When I want something rewritten, I can't get hold of a writer. Most of my time disappears into meetings and coordination."

The AI didn't answer with "how to catch a writer quickly." Instead, it worked with the user to think through "how much of what's in the manuscripts, the editorial corrections, and the emails could be handled without asking the writer directly" (Chapter 6). Because the user described the problem as it was, they reached an answer that an instruction would never have produced.

In another trial, a user said, "I want to learn the basics of Linux." Before starting to teach, the AI asked, "What do you want to do once you've learned Linux?" When it turned out the answer was "if I had to say, general knowledge," it changed its approach: instead of memorizing commands, it would start from "what ideas was Linux built on?"

---

**Under the Constitution**: Article 1 (Question the requirements and look for the purpose)
**Precedents**: [001 Purpose Before Title](../precedents/001_title_purpose.en.md), [004 Cut the Means and the Core Becomes Visible](../precedents/004_cut_the_means.en.md)

## Further reading (the author's articles on note, in Japanese)

- [Question the requirements. Eliminate tasks. Eliminate meetings.](https://note.com/kisaburo_y/n/ne189c75068cc)
- [Five steps that start with "Question the requirements" ― Before you mass-produce code with AI](https://note.com/kisaburo_y/n/n87f4e26ff6a2)
- [Make the means depend on the purpose](https://note.com/kisaburo_y/n/n19d282f26fd8)
- ["Do we even need that?" — Most inventions start from here](https://note.com/kisaburo_y/n/n49d50b1291d0)
- [Don't solve the problem. Break the premise. — And while I was saying that, "Glass Mask" (Garasu no Kamen) came to an end](https://note.com/kisaburo_y/n/n4cc3c9774943)
- [Don't tell the AI "do this" 💢 - Tell it "here's what I'm struggling with." The secret to mastering AI.](https://note.com/kisaburo_y/n/ncb6c1bb6747e)
- [The quality of a request is the responsibility of whoever makes it! 💢](https://note.com/kisaburo_y/n/nbeed14cecdeb)
- [Don't automate DB update work. Eliminate DB update work.](https://note.com/kisaburo_y/n/nd29a9bca8fb7)
- [Eradicate regular meetings! (lol)](https://note.com/kisaburo_y/n/n25466cda745d)
