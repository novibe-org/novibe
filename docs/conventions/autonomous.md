# Autonomous

**NoVibe decides what it can, and asks only what it can't**, for a project that sets this in `.novibe.yml`:

```yaml
autonomous: true
```

- **It takes the ticket to a draft pull request** with the spec and the design of one small slice, without a
  question when nothing is open. The build starts once the driver agrees there.
- **It decides** from the ticket, the project's features and ADRs, and its [research](research.md).
- **It asks** when binding sources contradict each other, when only the driver can know, or when nothing was
  found and a wrong choice would be hard to take back.
- **The pull request starts with what it decided**, and why, so the driver can correct it.

Not set? NoVibe asks round by round, as before. The setting holds for everyone who works in the repository;
where work for later goes is still the [issue tracker](issue-tracker.md) setting's.

The rules the steps follow are in [the plugin's reference](../../plugins/novibe/references/autonomous.md).
