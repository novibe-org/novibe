#!/bin/sh
# One path a line, as it is: -z, as git quotes an unusual one, ? for a line break in it, and bytes, as it need not be UTF-8.
staged=$(git diff --cached --name-only -z --diff-filter=ACMRT | LC_ALL=C tr '\n\0' '?\n')
[ -z "$staged" ] && exit 0

# Refuse to stage a credential file, by path rather than by content.
credentials=$(printf '%s\n' "$staged" \
  | LC_ALL=C grep -Ev '(\.|^|/)(example|sample|template)(\.[^/]+)?$' \
  | LC_ALL=C grep -E '(^|/)(secrets?(\.[^/]+)*\.ya?ml|\.env(\..+)?|\.dev\.vars(\..+)?|[^/]+\.secret(\..+)?)$' || true)

if [ -n "$credentials" ]; then
  echo "pre-commit: refusing to stage credential files:" >&2
  printf '%s\n' "$credentials" | LC_ALL=C sed 's/^/  /' >&2
  echo "pre-commit: if one is already tracked, git rm --cached <path> — the file stays on disk." >&2
  exit 1
fi

# Scan the staged changes for secrets, when gitleaks is installed.
if command -v gitleaks >/dev/null 2>&1; then
  gitleaks git --staged --no-banner --redact >/dev/null 2>&1 || {
    echo "pre-commit: gitleaks found a secret in the staged changes." >&2
    gitleaks git --staged --no-banner --redact >&2
    exit 1
  }
fi

exit 0
