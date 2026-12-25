# Issue tracker

**The project decides where work for later goes**: into its feature files as `@backlog` scenarios,
or into its issue tracker as tickets, where it can be prioritised, assigned and picked up. One
setting in `.novibe.yml` says which.

| `issue_tracker` | Work for later is |
|---|---|
| not set, or `none` | a scenario tagged `@backlog` |
| `github` | an issue in the repository's own GitHub Issues |
| `jira`, with its `project` | a ticket in that Jira project |

`/novibe:scaffold` asks once and writes the answer; or add the lines yourself.

## GitHub Issues

```yaml
issue_tracker: github
```

NoVibe creates the issues with the [GitHub CLI](https://cli.github.com), so it has to be installed
and logged in (`gh auth login`), with an account that may open issues in the repository.

## Jira

```yaml
issue_tracker: jira
project: PAY
```

`project` is the project's key, the part before the number in `PAY-123`.

Claude Code reaches Jira Cloud through
[Atlassian's MCP server](https://support.atlassian.com/atlassian-rovo-mcp-server/docs/getting-started-with-the-atlassian-remote-mcp-server/).
Each developer connects it once, then logs in with `/mcp` in a session:

```sh
claude mcp add --scope user --transport http atlassian https://mcp.atlassian.com/v2/mcp
```

It acts with that developer's own Jira permissions.

## Either way

- NoVibe shows the tickets first, and where they go. It creates them once the driver agrees.
- When it can't reach the tracker, it gives the driver each ticket's title and text to paste. So
  another tracker works too: name it in `issue_tracker`, and connect it if it has an MCP server.
- `@backlog` scenarios you already have stay valid, and the lint allows them. `/novibe:scaffold`
  offers to move them into tickets.
