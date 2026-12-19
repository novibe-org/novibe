# Code

**A comment states a constraint the code cannot express.** Everything else is narration, and
narration is the drift — it describes what the code said a month ago. If a comment explains
what something does, the name or the structure is what needed the work.

Agents are much worse at this than people, and get worse the longer a session runs.

## What `pre-push` refuses

A diff whose added comment lines exceed **both** a count (`COMMENT_BUDGET`, 3) and a share of
the added lines (`COMMENT_SHARE`, 25%). A share as well as a count because a new file earns its
header, while a refactor that is a quarter comments is narrating.

A comment is found by its file's own syntax — `//` and `/* */` in TypeScript, CSS or Go, `#` in
shell, YAML or Gherkin, `<!--` in markup, all of them in a file it does not know — wherever it
sits on the line, and never inside a string. So a trailing `// narration` counts, while a
shebang, a CSS `#id`, a Gherkin `* step`, a `https://` URL and the `# v4.1.0` after a pinned
action's SHA do not.

`COMMENT_GLOBS` names the files it reads. By default that is everything except prose — `.`
with `*.md`, `*.markdown`, `*.rst` and `*.txt` excluded — so no language is missed by omission.
Narrow it if a generated or vendored tree is noisy: a guard that matches nothing passes quietly,
and one you believe you have is worse than none.

Override with `ALLOW_COMMENTS=1`, deliberately.
