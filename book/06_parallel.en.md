[日本語](06_parallel.md)

# Chapter 6: Parallel — Don't Wait for What You Don't Need to Wait For

**Conclusion: Don't wait for things you don't have to wait for. Reduce real-time exchanges (synchronous), and turn them into exchanges where you leave a record and let the other person read it at their convenience (asynchronous).**

## Synchronous and Asynchronous

| | Synchronous | Asynchronous |
|---|---|---|
| Examples | Phone calls, meetings, face-to-face | Email, bulletin boards, shared records |
| The other person | Nothing moves forward unless they're there | Things move forward even if they're not there |
| Waiting | Arises | Rarely arises |
| Records | Hard to keep | Remain |

Meetings and phone calls aren't bad in themselves. But as long as you assume "I can't find out unless I ask on the spot," most of your work gets eaten up by "catching the other person."

## Don't Ask the Person — Ask the Agent

Precedent 006 is the record of this problem.

The author had long been troubled by the fact that when the person in charge is on vacation, in a meeting, or has left the company, there is no one to ask about their work. The editor who took part in the JibunDev trial also said, "I can't reach the writer when I want a rewrite," and "most of my time disappears into meetings and coordination."

But much of the substance of the work remains outside the person themselves: files, change histories, design documents, records of conversations with the AI, manuscripts and editorial corrections. If that person's AI investigates these, it can often answer without calling the person.

The author built a mechanism that keeps the dialogue with one's own AI intact and lets you connect to it from another machine, and named it **Ghost**.

> **Don't ask the person. Ask the agent.**

However, the agent doesn't impersonate the person. It "investigates" the person's work; it doesn't "become" the person. Only what it cannot decide even after investigating is handed to the person.

## A Human Is a Component the Pipeline Waits For

In the middle of an automated task, a human judgment is sometimes needed. If you hand the task off to the human and consider it finished, the rest stalls until someone remembers it.

Instead, build the system so that it **waits** for the human's judgment and, once the judgment comes in, carries on automatically. The human is not the endpoint of the work but one of the components the system waits for (AI is likewise a non-deterministic component).

The JibunDev installer is built this way. On the first screen, it waits for the user to press "OK" or "Cancel." It receives the answer in a machine-readable form; if OK, it continues with the setup, and if Cancel, it says "Nothing has been changed" and ends.

## Run Independent Things at the Same Time

Tasks unrelated to each other don't need to be lined up in sequence. If you run them at the same time, the waiting time disappears.

You can also have two AIs solve the same problem independently. If the results agree, you can be reassured; if they differ, you only need to investigate where they differ. That is the subject of the next chapter.

---

**Precedent**: [006 Don't Ask the Person, Ask the Agent](../precedents/006_ask_the_ghost.en.md)

## Read More (the author's note articles)

- [Ghost - 同期通信からの解放](https://note.com/kisaburo_y/n/n6da82043db42)
- [Ghost とは何か？](https://note.com/kisaburo_y/n/nbd6d981ac58a)
- [サイバーセキュリティは防疫のアナロジーで解け — 人類史は「非同期革命史」である](https://note.com/kisaburo_y/n/n4f173d02f585)
- [セブン‐イレブンから団地妻まで―非同期革命史観の誕生](https://note.com/kisaburo_y/n/nac37e11fcde3)
- [同期を捨て、記録を刻む ―― リングバッファが繋ぐ二つの世界](https://note.com/kisaburo_y/n/nb07e24c8d6c7)
- [🎵少～しも恐くないわ～(割り込みなんか)](https://note.com/kisaburo_y/n/nd065c10dcf19)
- [案件特化GPT ‐ 同期コミュニケーションと非同期コミュニケーションの統合](https://note.com/kisaburo_y/n/nd4ad6719aed7)
