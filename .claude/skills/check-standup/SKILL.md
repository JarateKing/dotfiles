---
name: check-standup
description: checks what work was done recently and reminds about it. Use for standups.
license: MIT
metadata:
	author: JarateKing
---

# Check standup

Help remind about work that was done for standup messages.

## Checking

If yesterday was a workday, check that day. If yesterday was a weekend, check as far back as Friday as well as whatever was done over the weekend.

The things to check are:

1. the repo in the current directory: commits, branches, merge requests
2. any subrepos within the current directory, checking the same things
3. Claude sessions

## Formatting

First, list all the work that was done.

Then create an example part of a standup message, that I can copy and potentially edit. It should look something like:

```
Yesterday: fixed errors on the store page, started working on terms and conditions notice
```

Keep each thing mentioned very short (no more than a few words, like the above) and don't specifically name tickets, merge request IDs, or reviews of other people's work that I did. The draft message can include things I did but isn't merged yet, no need to mention that it's currently unmerged.

After that, mention a list of current ongoing/unresolved work. Don't format this for standup messages, this is for my own personal benefit only.
