[日本語](02_question_requirements.md)

# Chapter 2: Question the Requirements ―― Separating Purpose from Means

**Bottom line: don't build exactly what you're asked for. Before you build anything, trace back to "what are they trying to achieve with this?" A request is not the goal.**

## A Request Is Not the Goal

People don't know their own needs. All they know is the inconvenience they feel with the means they are using now.

- Before the Web spread, no one said they wanted the Web.
- Before Twitter spread, no one said they wanted Twitter.
- Before generative AI spread, no one said they wanted generative AI.

So a request like "build me X" is usually just a restatement of the inconvenience of the current method. If you turn the request directly into a spec, you end up with a slightly faster version of that same inconvenient method.

## Tracing Back to the Purpose

Ask "What are you trying to achieve with that?" several times in a row.

```
Request: I want the reservation sheet to be easier to read in Excel
  └ Why? → Every night I retype the phone reservations, and I miss some
      └ Why retype them? → Because reservations only come in by phone
          └ Goal: I want to manage reservations accurately and with little effort
              └ Candidate means: Take reservations through an input form from the start (the retyping disappears)
```

The original request (making the Excel file easier to read) was only one means of getting closer to the goal.

## Make the means depend on the purpose

Don't make a single means carry many purposes.

For example, if you make a school responsible for education, childcare, the development of social skills, and food education all at once, every one of those purposes ends up half-done. The strain gets pushed into places that are hard to see, such as the teachers' private lives.

A means is strongest when it serves a single purpose. If the purpose changes, the means can be replaced as well.

## "Don't we just not need that?"

When you cut away the means one by one, you can see what truly matters.

JibunDev itself was born this way (Case 004). At first, the ideas included "selling PCs with a fully built development environment" and "selling cloud virtual machines." As we cut away the mechanisms for procurement, inventory, and authentication one by one, what remained in the end was "a constitution and a collection of case precedents to give to the AI." The installer and the environment are merely means of delivering it.

## Publishing something and getting it read are two different things

Case 001 is a record of a small failure. When the author was about to post a conversation with the AI on a blog, the AI reasoned, "Since this will be published, it should have a title that many people will want to read." But the purpose of that post was "a note so I could tell things apart later."

**Before optimizing the means (the title), confirm the purpose.** Even for articles published in the same place, the purpose differs from one article to the next.

## Don't tell the AI "do this." Tell it "here's the problem I'm having."

This is the only mindset you need when using JibunDev.

> **Consulting beats instructing, and describing your problem beats consulting.**

In one trial, a user who was an editor came to JibunDev for advice. "When I want something rewritten, I can't get hold of a writer. Most of my time disappears into meetings and coordination."

The AI didn't answer with "how to catch a writer quickly." Instead, it worked with the user to think about "how much of what's left in the manuscripts, the editing notes, and the emails could be settled without asking the writer directly" (Chapter 6). Because the user described the problem as it was, they arrived at an answer that an instruction would never have produced.

In another trial, a user said, "I want to learn the basics of Linux." Before starting to teach, the AI asked, "What do you want to do once you've learned Linux?" When it turned out that the answer was "if anything, general knowledge," the AI changed its approach. Instead of memorizing commands, it would start from "what ideas Linux was built on."

---

**In the Constitution**: One (Question the requirements; look for the purpose)
**Precedents**: [001 Purpose Before Title](../precedents/001_title_purpose.en.md), [004 Cut Away the Means and the Essence Appears](../precedents/004_cut_the_means.en.md)

## Further reading (the author's articles on note, in Japanese)

- [Question the requirements. Eliminate the work. Eliminate the meetings.](https://note.com/kisaburo_y/n/ne189c75068cc)
- [Five Steps That Start with "Question the Requirements" — Before You Mass-Produce Code with AI](https://note.com/kisaburo_y/n/n87f4e26ff6a2)
- [Make the means depend on the purpose](https://note.com/kisaburo_y/n/n19d282f26fd8)
- ["Do we even need that?" — Most inventions start here](https://note.com/kisaburo_y/n/n49d50b1291d0)
- [Don't solve the problem. Break the premise. — And then I said that, and *Glass Mask* came to an end](https://note.com/kisaburo_y/n/n4cc3c9774943)
- [Stop telling the AI "do this" 💢 - Say "here's the problem I'm having." The secret to getting the most out of AI.](https://note.com/kisaburo_y/n/ncb6c1bb6747e)
- [The person making the request is responsible for guaranteeing its quality! 💢](https://note.com/kisaburo_y/n/nbeed14cecdeb)
- [Don't automate the DB update work. Eliminate the DB update work.](https://note.com/kisaburo_y/n/nd29a9bca8fb7)
- [Eliminate the regular meetings! (lol)](https://note.com/kisaburo_y/n/n25466cda745d)
