[日本語](00_introduction.md)

# Prologue: Why Are There So Many Pointless Jobs in the World?

**Conclusion: Most pointless work arises because people keep doing things by hand every time, instead of doing the work of building a system.**

## Work means building a system that reduces work.

Suppose there is someone at a small shop who retypes into Excel, every night, the reservations they took over the phone.

If you take this person's problem to be "retyping is slow," the answer becomes "keyboard practice" or "a tool that makes typing faster."
But what you really want to get rid of may be the retyping itself. If you take reservations through an input form from the start, the retyping disappears.

| View | Answer | Amount of work |
|---|---|---|
| Speed up retyping | Practice, input assistance | Reduces it slightly |
| Eliminate retyping | Receive reservations as data from the start | Disappears |

In this book, "work" means the latter. **Work means building a system that reduces work.** When you notice that you are repeating the same task, that is your signal to build a system.

## Don't make things convenient. Eliminate the inconvenience.

Adding "convenient features" usually makes a system more complicated. The more complicated it gets, the more joints there are between parts. Bugs breed at those joints (Chapter 1).

So the first question to ask is not "What can we add to make this convenient?" but "What is the source of the inconvenience, and can we eliminate it?"

## Externalizing Computational Cost: Covering the Defender's Convenience with the User's Labor

Even while I was writing this book, something like this happened.

The author publishes conversations with an AI (ChatGPT) and turns them into articles. However, the images the AI drew during those conversations cannot be extracted by machine, because the service uniformly prohibits automated extraction. As a result, the author saves the images by hand, one at a time.

The author and ChatGPT organized this in the language of sets in their dialogue.

- A: Harmful extraction
- B: Extraction by machine

What we actually want to protect is A. But because A is hard to identify, B is banned wholesale. As a result, the work for the parts of B that are not A (such as an author using their own conversations themselves) gets pushed onto users as manual labor.

> **Don't fill the error caused by approximating a set with the user's labor.**

This manual work never appears on the service's books. So nothing pushes to eliminate it. Many of the pointless jobs in the world take this form.

## How to Use This Book

- You can start reading from any chapter.
- You can start using JibunDev without reading this book. The AI inside JibunDev has already read the same way of thinking (the constitution) that this book describes. If you tell it what's troubling you, the ideas will come to you.
- At the end of each chapter, I've included the relevant **articles of the constitution** and **precedents**, along with **the author's articles** for readers who want to go further.

This book is an entry point for humans. The "constitution" is the entry point to the same philosophy for AI. The two say the same thing in different words.

## ⚠️ Warning: JibunDev gives you the "freedom to break things"

The AI inside JibunDev works on your PC, creating and changing files together with you. Things don't always go well.

- From the author (Kisaburo Yamada): **"JibunDev is about as dangerous as Windows Update. If you're worried, install it on a dedicated PC."**
- If it breaks, try fixing it. Fixing things is one of the best ways to learn.
- If you can't fix it, uninstall and reinstall. Note, however, that reinstalling only restores things inside JibunDev.

| Where it broke | Whether reinstalling restores it |
|---|---|
| Inside JibunDev (settings, tools) | It is restored. However, any files you created inside JibunDev will also be deleted, so copy anything you want to keep somewhere else first |
| Files on the Windows side that the AI changed outside JibunDev | Not restored |
| Impact on other Linux environments (WSL) on the same PC | Not restored (this actually happened on 2026-12-10) |

So if the AI tries to change files outside JibunDev, take a moment to pause before you grant permission.

---

## Further reading (the author's articles on note, in Japanese)

- [Work means building systems that reduce work.](https://note.com/kisaburo_y/n/na0425827d8a5)
- [Before you speed up your work, cut your work down 💢](https://note.com/kisaburo_y/n/n17e2f1bb1c4d)
- [Don't make it convenient 💢 Eliminate the inconvenience 💢 — the absurdity of supporting work that shouldn't exist in the first place](https://note.com/kisaburo_y/n/n5ecfa80b1dbf)
- [What Did Microsoft Take from Humanity? — Seen Through ChatGPT's Voice Settings, the Negative Externalities of an IT Industry That Forces Users into Trial and Error](https://note.com/kisaburo_y/n/na3ca377ffe84)
- [Don't regulate negative externalities. Put them on the market.](https://note.com/kisaburo_y/n/n68fc583d9acb)
- [AI Is a "Brain Workout Machine"](https://note.com/kisaburo_y/n/n7bf8e1ede970)
- [Humans! Master the "Distributed Autonomous Recursive Parallel Fist"!](https://note.com/kisaburo_y/n/ne578670f3782)
