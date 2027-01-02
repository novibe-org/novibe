#!/bin/sh
# Git runs a copy of the default branch's hooks: with core.hooksPath in the working tree, checking
# out a stranger's branch would run the hooks that branch brings. Run this as the default branch
# has it, never from the working tree:
#   git show refs/remotes/origin/HEAD:.githooks/install.sh | sh
set -eu
hooks=$(git rev-parse --path-format=absolute --git-common-dir)/novibe-hooks
default=$(git rev-parse -q --verify refs/remotes/origin/HEAD || git rev-parse -q --verify refs/remotes/origin/main)
copy=$(mktemp -d "$hooks.XXXXXX")
trap 'rm -rf "$copy"' EXIT
git archive --format=tar "$default:.githooks" | tar -x -C "$copy"
[ -x "$copy/pre-push" ]
rm -rf "$hooks"
mv "$copy" "$hooks"
git config core.hooksPath "$hooks"
