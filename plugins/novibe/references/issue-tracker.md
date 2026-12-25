# Issue tracker

**The project decides where work for later goes**, by one setting in `.novibe.yml`:

```yaml
issue_tracker: github
```

`github` means the repository's own GitHub Issues. Another tracker names its project too:

```yaml
issue_tracker: jira
project: PAY
```

| `issue_tracker` | Work for later is |
|---|---|
| not set, or `none` | a scenario tagged `@backlog` in its feature file, or a ticket in a planning tool the driver has connected, where they prefer one |
| `github`, `jira`, … | a ticket in that tracker, never a new `@backlog` scenario |

Never set or change it unasked: it changes how the team works. A project that has not set it is not
missing anything.

**With a tracker named:**

- **A ticket says who wants what, why, and when it is done.** An example the driver has already
  agreed goes in as they agreed it; nothing they have not said is written as if they had.
- **Creating or changing one is the driver's call** — show the tickets in one list, with the
  tracker and project they go to and whether anyone can read them there, and write them once the
  driver agrees. Look first for one that already covers it, and propose extending that instead.
- **Can't reach the tracker?** Give the driver each ticket's title and text to paste. Never leave
  it out, and never park it in a file instead.
- **`@backlog` scenarios from before stay valid.** Leave them where they are until the driver asks to
  move them. Moving one: its ticket first, then out of its feature file.
