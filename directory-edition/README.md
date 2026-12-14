# Pre-delivery Check

A skill for freelance and contract developers. Run it before you hand a project to a client or make a repository public.

Claude searches the folder for hardcoded keys, likely personal data and risky files, checks the git history for known key formats, walks through a review by eye, compares the work with your acceptance criteria, and writes a one-page report with a verdict: PASS, FIX FIRST or STOP.

## Use
Ask Claude in your own words. The report is saved to `delivery/check.md`.

- "Run a pre-delivery check on the app folder."
- "Can I make this repo public? Check the git history for keys too."
- "Before I hand this over, compare it with the acceptance criteria in SPEC.md."

If the report misses a file, tell Claude which folder to include. Report problems at https://github.com/nn-nissy1010/pre-delivery-check/issues

## What it runs and what it sends
- This plugin contains instructions only. It has no scripts, hooks or servers, and it adds no network connections
- Claude uses its own file search, and git in read-only commands if the folder is a git repository
- The only file it writes is the report
- Files that Claude opens during the check become part of your conversation with Claude, like any other file you ask it to read. The skill tells Claude to list file names first and to keep values out of the report and the chat
- Nothing is deleted, rotated or sent without your approval

## Limits
The search looks for common formats. It will miss some secrets and flag some harmless text. No matches does not mean safe, so do the review by eye every time.

See LICENSE.txt for terms of use.

## Privacy
Nissy works receives no data from this plugin. See the [Privacy](https://github.com/nn-nissy1010/pre-delivery-check/blob/main/directory-edition/PRIVACY.md) page.
