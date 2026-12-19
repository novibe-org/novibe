#!/bin/sh
[ "${ALLOW_CONFLICT:-}" = "1" ] && exit 0

# git's own check, so it reads only added lines and honours a file's conflict-marker-size.
found=$(git diff --cached --check 2>/dev/null | grep 'leftover conflict marker')
if [ -n "$found" ]; then
  echo "pre-commit: a merge conflict marker is still staged:" >&2
  printf '%s\n' "$found" | sed 's/^/  /' >&2
  echo "pre-commit: finish the merge, or override: ALLOW_CONFLICT=1 git commit" >&2
  exit 1
fi
exit 0
