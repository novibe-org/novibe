#!/bin/sh
# The internal-researcher agent reads text anyone may have written (an issue, a comment) next to private
# data. Whatever such a text talks it into, it can only read: everything not listed here is refused.
# Every other agent and the session itself pass untouched.
input=$(cat)
case $input in
  *internal-researcher\"*) ;;
  *) exit 0 ;;
esac

refuse() {
  echo "internal-researcher only reads: $1" >&2
  exit 2
}
command -v jq >/dev/null 2>&1 || refuse "jq is not installed, so its tool calls can't be checked. Report NOT RUN: jq is not installed."

verdict=$(printf '%s' "$input" | jq -r '
  # One shell word: plain characters, or a quoted text, alone or after = or :. No operator, expansion or
  # line break gets through, and no option hidden in quotes.
  def plain: "[A-Za-z0-9_./,=:@#%+~-]";
  def quoted: "(?:\u0027(?!-)[^\u0027\\n\\r]*\u0027|\"(?!-)[^\"$`\\\\!\\n\\r]*\")";
  def words: "(?: +(?:" + plain + "+[=:]" + quoted + "|" + plain + "+|" + quoted + "))*";
  def simple(start): test("\\A(?:" + start + ")" + words + " *\\z");

  def bash:
    if simple("gh search (?:code|commits|issues|prs|repos)") then
      (test(" (?:--jq|-q|--template|-t)") | not)
    elif test("\\Agh (?:repo (?:list|view)|(?:issue|pr|release|label) list|(?:issue|pr|release) view|pr (?:diff|checks))(?: +[A-Za-z0-9_./,=:@#-]+)* *\\z") then
      # HOST/OWNER/REPO or an address would reach another host than the one gh is signed in to.
      (test("//|[^ ]*/[^ ]*/") | not)
    elif test("\\Agh api (?:-H \"Accept: application/vnd.github.raw(?:\\+json)?\" )?repos/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/(?:contents|readme|git/trees)(?:/[A-Za-z0-9_./@%+-]*)? *\\z") then
      true
    elif simple("git (?:log|show|blame)") then
      (test(" --(?:ou|ext|te)") | not)
    elif simple("grep") then
      # A long option can start a program in some builds of grep.
      ([scan(" --[a-z-]+")] - [" --include", " --exclude", " --exclude-dir"] | length == 0)
    else simple("ls|cat|head|wc") end;

  # Connected tools are judged by their name, the only thing every server gives: a reading verb, no
  # changing one, and no address to send anything to.
  def connected:
    (.tool_name | split("__")) as $name
    | ($name[-1] | gsub("(?<a>[a-z0-9])(?<b>[A-Z])"; "\(.a)_\(.b)") | ascii_downcase | [splits("[^a-z0-9]+")]) as $verbs
    | ($name[1:-1] | join("_") | ascii_downcase) as $server
    | ($verbs | any(IN("get", "list", "search", "read", "find", "fetch", "view", "lookup")))
      and ($verbs | any(IN("create", "update", "delete", "remove", "add", "edit", "set", "write", "send", "post",
        "put", "patch", "move", "copy", "archive", "merge", "comment", "reply", "upload", "publish", "insert",
        "run", "execute", "exec", "invoke", "call", "trigger", "assign", "transition", "close", "open", "start",
        "stop", "approve", "submit", "save", "import", "share", "invite", "mark", "replace", "url", "web",
        "browser", "crawl", "scrape")) | not)
      and ($server | test("fetch|web|browser|playwright|puppeteer|chrome|brave|tavily|firecrawl|perplexity|(^|_)exa(_|$)") | not)
      and ([.tool_input | .. | strings | select(test("://"))] | length == 0);

  if ((.agent_type // "") | test("(^|:)internal-researcher$") | not) then "pass"
  elif .tool_name == "Bash" then
    if (.tool_input.command | type == "string") and (.tool_input.run_in_background != true)
      and (.tool_input.dangerouslyDisableSandbox != true) and (.tool_input.command | bash)
    then "pass" else "bash" end
  elif (.tool_name | IN("Read", "Glob", "Grep", "LS", "LSP", "ToolSearch", "ListMcpResourcesTool", "ReadMcpResourceTool",
    "SubagentHandback", "StructuredOutput")) then "pass"
  elif (.tool_name | startswith("mcp__")) and connected then "pass"
  else "tool" end
' 2>/dev/null) || verdict=error

case $verdict in
  pass) exit 0 ;;
  bash) refuse "one plain command per call, without pipes, redirection, variables or addresses: gh search, gh repo list|view, gh issue|pr|release list|view, gh pr diff, gh api repos/<owner>/<repo>/contents/<path>, git log|show|blame, grep, ls, cat, head, wc. Don't look for a way around this; what you can't read goes under Not searched." ;;
  tool) refuse "this tool may change or send something. Don't look for a way around this; what you can't read goes under Not searched." ;;
  *) refuse "this call could not be checked." ;;
esac
