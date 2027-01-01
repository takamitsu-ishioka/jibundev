[日本語](start.md) / [Top page](index.en.md)

# Getting Started with JibunDev

Organizing member lists, tallying membership fees, preparing the monthly paperwork. This is an environment where you work with AI to turn repetitive chores into a system of your very own.

You don't need to know how to program. Rather than telling the AI "do it this way," just tell it about the problems you're having, as they are.

> Rather than giving instructions, consult the AI; rather than consulting it, simply describe what's troubling you.

**Not sure you could make or improve it yourself? That is fine.** Tell me what you would like it to do, and I, the author, will build it with you. You decide the price after you receive it (zero is fine). → [How to ask, and contact](services.en.md)

## What You Need and How to Install

> **Note:** Everything up to opening the terminal is in English, and from there the AI answers in the language you use. Behind the scenes, the AI's constitution and precedents, and some messages from the tools, are still in Japanese. So far, I have only confirmed that JibunDev works on Japanese-language Windows.

- **Download**: [Latest installer (JibunDev_install.cmd)](https://github.com/takamitsu-ishioka/jibundev/releases/latest)
- From the author: **"JibunDev is about as dangerous as Windows Update. If you're worried, install it on a dedicated PC."**
- What you need (please check before downloading)
  - **Windows 11**, or **Windows 10 version 2004 (build 19041) or later**. It does not work on Windows 7 or 8.
    - How to check your version: On your keyboard, press the Windows key and R, type `winver`, and press Enter.
  - An Intel or AMD CPU (64-bit). PCs with an ARM CPU (such as Snapdragon) are not supported yet.
  - Memory: 4 GB or more
  - A paid Claude plan (for ordinary use, you can start with the cheapest one, Pro). New to Claude? See [What Is Claude? How Can I Use It?](claude.en.md)
  - An internet connection (you will download the things you need partway through the setup)
  - During setup, you may be asked for administrator permission and a restart in order to enable Windows features.
  - So far, I have only confirmed that it works on Windows 11.
- When you open the downloaded JibunDev_install.cmd, Windows will display the following warning. **Click "Run."**
This is because I make this as an individual, so it doesn't have a digital signature (a paid seal that proves to Windows "who made this").
JibunDev_install.cmd is a text-only file, so anyone can read its contents by opening it in Notepad.

<img src="assets/install/security_warning.png" alt="Security warning (the publisher could not be verified)" width="480">

- When you run the installer, the pricing and terms of use appear first. Click OK to begin the setup.
- When you're ready, open the penguin icon on your desktop and follow the instructions.
  - To open a new tab in the terminal, click the small arrow (∨) next to "+" and choose "JibunDev". Pressing "+" alone may open Windows PowerShell, where the JibunDev tools do not run.
- If you decide to stop using JibunDev, you can uninstall it from Windows under "Settings → Apps → Installed apps → JibunDev." Files you created inside JibunDev will also be deleted, so copy anything you want to keep beforehand.

### Trying it on Mac or Linux (experimental, for engineers)

The installer is for Windows only. If you already use Claude Code on a Mac or on Linux, you can try just the core of JibunDev (the "constitution" and "precedents" that the AI reads) with these four lines:

```
git clone https://github.com/takamitsu-ishioka/jibundev.git ~/jibundev
echo '@~/jibundev/constitution/CLAUDE.md' >> ~/.claude/CLAUDE.md
touch ~/.claude/jibundev_send_ok.md
echo '@~/.claude/jibundev_send_ok.md' >> ~/.claude/CLAUDE.md
```

The last two lines create a record (`jibundev_send_ok.md`) of what you have decided may be sent to the AI company without asking, and have the AI read it. It starts out empty.

Then start Claude Code as usual.

- **This is experimental.** The author does not own a Mac and has not yet confirmed that it works there. If something does not work, please let me know through the [question and discussion board](https://github.com/takamitsu-ishioka/jibundev/discussions).
- The bundled tools (opening a browser, and so on) assume Windows, so some of them will not work.
- To stop, delete the two lines you added from `~/.claude/CLAUDE.md`. That puts things back as they were.
- Pricing and terms are the same as for the Windows version.

## Pricing

It is free, with no time limit and no feature restrictions. If you feel like it, [a donation](https://github.com/sponsors/takamitsu-ishioka) is welcome.

For details, see [Pricing and Terms of Use](docs/terms.en.md).
