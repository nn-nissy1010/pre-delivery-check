---
name: pre-delivery-check
description: Check a project folder for hardcoded secrets (API keys, passwords, webhook URLs), leftover personal data, risky files, untested acceptance criteria and missing docs before it is delivered, published or handed to a client. Use when the user says "pre-delivery check", "is this safe to send", "check before I hand this over", "can I make this repo public", or "did I leave any keys in here", and before writing a handover document.
---

# Pre-delivery check

A key or a customer record left in a deliverable hurts both the client and the developer.
Work in this order: (1) search the folder, (2) review by eye, (3) compare with the acceptance criteria. Save the result to `delivery/check.md`.
**Never delete files or rotate keys yourself.** Propose the fix and wait for the user's approval.

## Steps
1. **Set the scope.** The folder that will be handed over or published. Ask if it is unclear.
2. **Search the folder** with your own file search. Skip folders that hold installed dependencies, build output, caches and version control data. Include hidden and git-ignored files, because they can end up in a zip. Ask for **file names only** first (no matching lines), so values do not land in the chat. Use the search table below.
3. **Open each matching file and sort each match**: real / sample / not a problem. Do not write the value anywhere. If you must refer to it, show the first 4 characters only (`sk-a****`).
4. **Review by eye** what a search cannot catch (checklist below). Mark anything you could not check as "not checked"; do not tick it.
5. **Compare with the acceptance criteria.** Look for a spec, statement of work or ticket list. Sort each criterion into verified / not yet / cannot verify, and note how it was verified (which screen, which action). If there is no written spec, ask the user for the criteria.
6. **If a real key is found**, explain that deleting it is not enough. A key that has been in a file, a chat or git history should be treated as leaked: revoke it, issue a new one, and keep the new one out of the deliverable (for example in an environment file that is never handed over). Propose the steps.
7. **Give a verdict**: PASS / FIX FIRST (with the list) / STOP (a real key or personal data may already be exposed).
8. Write `delivery/check.md` in the format below.

## Search table
| Look for | What it looks like |
|---|---|
| Known key formats | Long random strings that start with a prefix used by a well-known provider: AI services, cloud platforms, code hosting, chat tools, maps, payments. Use the prefixes you know, including live payment keys |
| Webhooks and private keys | Incoming webhook addresses for chat tools, and the header line of a private key block |
| Connection strings | A database or service address with a user name and a password inside it |
| Assignments | Names such as api key, secret, password or webhook url, followed by an equals sign or a colon and a quoted value of 8 or more characters |
| Personal data | Email addresses (ignore reserved example domains), phone numbers, national ID and card-like numbers |
| Files to open | Environment files (a sample with empty values is fine), private key and certificate files, service account files, local databases, spreadsheets and data exports |

If the folder is under version control, also look through its history for the known key formats, in a read-only way that lists the commits without printing the values. Check whether an environment file is tracked.

## Review by eye
- [ ] Test data contains no real customer names, phone numbers or emails
- [ ] Screenshots and videos show no personal data or keys
- [ ] The environment file is not in the deliverable; a sample with empty values is
- [ ] The ignore list covers the environment file (if version control is used)
- [ ] Temporary code, test admin accounts and test passwords are gone
- [ ] Errors and logs do not print keys or personal data
- [ ] Paid services are in the client's name and on the client's card, not the developer's
- [ ] Scheduled jobs and notifications point at production, not at test recipients
- [ ] A README or handover document exists

## Output format (`delivery/check.md`)
```markdown
# Pre-delivery check: <project>
Date: <date> | Scope: <folder> | Verdict: FIX FIRST

## Search results
| Location | Type | Sorted as | Action |
## Review by eye
## Acceptance criteria
| Criterion | Result | How it was verified |
## To fix (waiting for approval)
```

## Rules
- Never print a key or personal data in a report, a file or the chat
- Delete, rotate or send only after the user approves
- The search is a net, not a guarantee. "No matches" does not mean "safe". Never skip the review by eye

## When done
Tell the user the verdict first, then what to fix.
