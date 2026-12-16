[日本語](index.md)

# JibunDev

### Supporting every kind of intellectual work, for everyone

<img src="assets/icon/JibunDev1.png" alt="JibunDev" width="160">

**If you ask AI, you get one flyer. With JibunDev, you get a system that will keep making flyers for you from then on.**

Organizing member lists, tallying membership fees, preparing the monthly paperwork. This is an environment where you work with AI to turn repetitive chores into a system of your very own.

You don't need to know how to program. Rather than telling the AI "do it this way," just tell it about the problems you're having, as they are.

> Rather than giving instructions, consult the AI; rather than consulting it, simply describe what's troubling you.

## Replay the Conversations

You can replay real conversations between the author and AI as they happened. The replay pauses at key points and shows commentary. No sign-up is needed; just open it in your browser. (The conversations are in Japanese.)

- "<a href="https://takamitsu-ishioka.github.io/survival-strategy/platon/on_demand_ad_hoc_statistics/" target="_blank">Don't Let AI Count the Statistics. Let It Read</a>" — has talk of "rule-making" really increased? As they dig into parliamentary records, the first answer of 2.4 times falls apart
- "<a href="https://takamitsu-ishioka.github.io/survival-strategy/platon/onion/" target="_blank">The Birth of the Onion</a>" — the day JibunDev's structure was found in conversation rather than designed in advance
- "<a href="https://takamitsu-ishioka.github.io/survival-strategy/platon/worldview/" target="_blank">Stories Are What Change a Person's Worldview</a>" — it starts from the worry: "Can ordinary people draw out the power of JibunDev?"
- "<a href="https://takamitsu-ishioka.github.io/survival-strategy/platon/purpose_before_plan/" target="_blank">Don't Bring a Plan. Bring a Purpose!</a>" — a simple question about a wrist-worn sensor grows into building a medical system in-house

For more, see the <a href="https://takamitsu-ishioka.github.io/survival-strategy/platon/" target="_blank">list of all recorded conversations</a> (in Japanese; one record is also available in English).

The system that replays them is called <a href="https://takamitsu-ishioka.github.io/systems/platon.html" target="_blank">PLATON</a> (page in Japanese).

## The Creator

**Kisaburo Yamada (real name: Takamitsu Ishioka)**. I'm a programmer born in 1957.
I started out in machine translation research and development, and have been making software for over 40 years.
My email client for Windows, "Denshin Hachigo," won a prize at the 5th Free Software Grand Prize (フリーソフトウェア大賞) in Japan.
JibunDev is my working environment and way of thinking, packaged in a form that can be distributed together with the AI.

- Contact: [y.kisaburo@gmail.com](mailto:y.kisaburo@gmail.com)
- X (Twitter): [@kisaburo_y](https://twitter.com/kisaburo_y)
- note: [https://note.com/kisaburo_y](https://note.com/kisaburo_y)
- Detailed background: [https://www.starship.jp/](https://www.starship.jp/)
- Service menu and profile: [here](services.en.html)

## A Word from the Author

Claude Code is reasonably smart even out of the box, but give it a "constitution" and it becomes remarkably smart.
JibunDev has the philosophy that Kisaburo Yamada built over 40 years written into it as its "constitution."
Developing together with JibunDev has reached the same level as developing together with Zorac.

<small>※ Zorac: An artificial intelligence that appears in science fiction author James P. Hogan's "Giants" series (the Giants Star series). It conducts advanced analysis and reasoning while conversing with humans in natural language, and it not only understands human humor but also makes witty jokes of its own. It is portrayed as an intellectual partner to humans.</small>

## Get Started

> **Note:** Everything up to opening the terminal is in English, and from there the AI answers in the language you use. Behind the scenes, the AI's constitution and precedents, and some messages from the tools, are still in Japanese. So far, I have only confirmed that JibunDev works on Japanese-language Windows.

- **Download**: [Latest installer (install.cmd)](https://github.com/takamitsu-ishioka/jibundev/releases/latest)
- From the author: **"JibunDev is about as dangerous as Windows Update. If you're worried, install it on a dedicated PC."**
- What you need (please check before downloading)
  - **Windows 11**, or **Windows 10 version 2004 (build 19041) or later**. It does not work on Windows 7 or 8.
    - How to check your version: On your keyboard, press the Windows key and R, type `winver`, and press Enter.
  - Memory: 4 GB or more
  - A paid Claude plan (for ordinary use, you can start with the cheapest one, Pro). New to Claude? See [What Is Claude? How Can I Use It?](claude.en.md)
  - An internet connection (you will download the things you need partway through the setup)
  - During setup, you may be asked for administrator permission and a restart in order to enable Windows features.
  - So far, I have only confirmed that it works on Windows 11.
- When you open the downloaded install.cmd, Windows will display the following warning. **Click "Run."**
This is because I make this as an individual, so it doesn't have a digital signature (a paid seal that proves to Windows "who made this").
install.cmd is a text-only file, so anyone can read its contents by opening it in Notepad.

<img src="assets/install/security_warning.png" alt="Security warning (the publisher could not be verified)" width="480">

- When you run the installer, the pricing and terms of use appear first. Click OK to begin the setup.
- When you're ready, open the penguin icon on your desktop and follow the instructions.
  - To open a new tab in the terminal, click the small arrow (∨) next to "+" and choose "JibunDev". Pressing "+" alone may open Windows PowerShell, where the JibunDev tools do not run.
- If you decide to stop using JibunDev, you can uninstall it from Windows under "Settings → Apps → Installed apps → JibunDev." Files you created inside JibunDev will also be deleted, so copy anything you want to keep beforehand.

### Trying it on Mac or Linux (experimental, for engineers)

The installer is for Windows only. If you already use Claude Code on a Mac or on Linux, you can try just the core of JibunDev (the "constitution" and "case law" that the AI reads) with these two lines:

```
git clone https://github.com/takamitsu-ishioka/jibundev.git ~/jibundev
echo '@~/jibundev/constitution/CLAUDE.md' >> ~/.claude/CLAUDE.md
```

Then start Claude Code as usual.

- **This is experimental.** The author does not own a Mac and has not yet confirmed that it works there. If something does not work, please let me know through the [question channel](#ask-a-question).
- The bundled tools (opening a browser, and so on) assume Windows, so some of them will not work.
- To stop, delete the line you added from `~/.claude/CLAUDE.md`. That puts things back as they were.
- Pricing and terms are the same as for the Windows version.

## Pricing

If you find it useful, pay 9,800 yen. If you don't, it's free. There is no time limit and no feature restrictions. Payments will be accepted starting April 1, 2027.

For details, see [Pricing and Terms of Use](docs/terms.en.md).

## Read

- [Introductory book *Executable Philosophy*](book/README.en.md)
- [Case Collection (Precedents)](precedents/README.en.md) — A record of how the AI thought through real consultations, what it chose, and what it set aside
- <a href="jibundev_model/" target="_blank">The jibundev Model</a> — The ideal and the reality of JibunDev side by side, from the whole down to the details (in Japanese)

## Ask a Question

- [Question and Discussion Board (GitHub Discussions)](https://github.com/takamitsu-ishioka/jibundev/discussions)
- Once you've installed JibunDev, the fastest way is to ask the JibunDev AI directly.

---

Author: Kisaburo Yamada (Takamitsu Ishioka) / Free to modify and redistribute (please keep the credit).
