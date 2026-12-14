# Pre-delivery Check

A skill for freelance and contract developers. Run it before you hand a project to a client or make a repository public.

It scans the folder for hardcoded keys, likely personal data and risky files, checks the git history for known key formats, walks through a review by eye, compares the work with your acceptance criteria, and writes a one-page report with a verdict: PASS, FIX FIRST or STOP.

- The scan script is read-only, makes no network calls and never prints the value it found
- Nothing is deleted, rotated or sent without your approval
- Needs bash, grep and find (macOS, Linux, or WSL / Git Bash on Windows). Git is optional

## Install (Claude Code)
```
/plugin install nissy-pre-delivery-check --marketplace nn-nissy1010/pre-delivery-check
```

## Use
Ask your agent: "Run a pre-delivery check on the app folder." The report is saved to `delivery/check.md`.

## Limits
The scan looks for common formats. It will miss some secrets and flag some harmless text. No matches does not mean safe, so do the review by eye every time.

See LICENSE.txt for terms of use.
