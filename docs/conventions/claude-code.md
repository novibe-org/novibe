# Claude

**Every Claude session turns the guards on.** Git runs a repository's hooks only once
`core.hooksPath` points at them, and that setting lives in each clone, not in the repository — so
a session that starts in a fresh clone would push past every guard.

**The hooks run from the default branch, never from the branch checked out.** Pointed at
`.githooks/` in the working tree, git would run whatever hooks a stranger's branch brings as soon
as it is checked out, with your logins at hand. So [`install.sh`](../../.githooks/install.sh), read
from the default branch as last fetched, copies them into the clone's `.git`, and git runs that
copy. A change to a guard therefore takes effect in the first session after it is merged.

Starting Claude Code on a stranger's branch still runs the settings that branch brings. Read such a
branch on GitHub first, or in a clone of its own.

A `SessionStart` hook sets it, wherever the session runs. Copy this repository's
[`.claude/settings.json`](../../.claude/settings.json), or add its hook to yours; point it at
wherever your hooks live.

Locally, Claude Code runs a repository's hooks once you have accepted the folder's trust dialog.
Pushing without Claude takes one line, once per clone and again after a guard changed:

```
git show refs/remotes/origin/HEAD:.githooks/install.sh | sh
```
