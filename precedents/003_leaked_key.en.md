[日本語](003_leaked_key.md)

# Precedent 003: Don't hold what you must protect. Don't put secrets in a public place under a name everyone knows

## Problem

I worked with an AI to sort out the secrets that were written directly in the web server's program (such as the cloud administrator's key) and moved them to a separate file, `.env`.

## Prerequisites

- Separating secrets from the program and putting them in `.env` is regarded as a well-known good practice.
- The original storage location (inside the program) kept its contents hidden from the Web. Nowhere was it written down what it had been "protecting against".
- It was moved to the Web's public folder. There was also no setting to deny `.env`.
- That key was for a feature we no longer used.

## Result

After I moved it, **2 minutes later**, an automated program that scans for `.env` stole the key and took over the cloud. A large amount of spam was sent.

## Rule

- **Don't hold what you must protect.** Delete keys, permissions, and data you don't use. If you don't have them, they can't be stolen.
- **Names everyone uses are known to attackers too.** If you follow a convention, also adopt that convention's well-known weaknesses and the ways to defend against them.
- **Before tidying up, check what the original form was protecting.** Don't quietly remove a fence just because no reason is written for it.
