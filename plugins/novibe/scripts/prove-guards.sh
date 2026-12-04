#!/bin/sh
set -u

repo=$(git rev-parse --show-toplevel)
cd "$repo"
tree=$(mktemp -d "${TMPDIR:-/tmp}/novibe.XXXXXX")
rmdir "$tree"
git worktree add -q --detach "$tree" HEAD
[ -d node_modules ] && ln -s "$repo/node_modules" "$tree/node_modules"
fake_base=
if ! git rev-parse -q --verify refs/remotes/origin/main >/dev/null; then
  git update-ref refs/remotes/origin/main HEAD
  fake_base=1
fi
branch=novibe-proof-$$
trap 'cd "$repo"; git worktree remove --force "$tree"; git branch -q -D "$branch" 2>/dev/null; [ -n "$fake_base" ] && git update-ref -d refs/remotes/origin/main' EXIT
cd "$tree"
failed=0

prove() {
  guard=$1
  subject=$2
  shift 2
  mkdir -p features docs/architecture docs/adrs src
  "$@"
  git add -A -f -- . ':!node_modules'
  if [ "$guard" = security ]; then
    .githooks/pre-commit.d/security.sh >/dev/null 2>&1
  else
    git commit -qm "$subject" --no-verify
    .githooks/pre-push.d/"$guard".sh </dev/null >/dev/null 2>&1
  fi
  if [ $? -ne 0 ]; then
    echo "red $guard"
  else
    echo "GREEN $guard: it let the planted violation through; is its tool installed?"
    failed=1
  fi
  git reset -q --hard HEAD
  git clean -qfdx -e node_modules
  git reset -q --hard "$start"
}

start=$(git rev-parse HEAD)
prove security "" sh -c 'echo KEY=1 > .env'
prove code "feat: planted" sh -c 'printf "// a\n// b\n// c\n// d\n// e\nexport const z = 1;\n" > src/planted.ts'
prove phases "spec: planted" sh -c 'echo planted > src/planted.txt; printf "@id:planted\nFeature: Planted\n\n  Scenario: One\n    Given a thing\n" > features/planted.feature'
prove gherkin "spec: planted" sh -c 'printf "Feature: Planted\n\n  Scenario: One\n    Given a thing\n" > features/planted.feature'
prove likec4 "arch: planted" sh -c 'printf "model {\n  a = nokind \"A\"\n}\n" > docs/architecture/planted.c4'
prove madr "arch: planted" sh -c 'echo "# planted" > docs/adrs/planted.md'

if command -v gh >/dev/null 2>&1; then
  git switch -q -c "$branch"
  mkdir -p "$tree/.proof"
  printf '#!/bin/sh\necho CLOSED\n' >"$tree/.proof/gh"
  chmod +x "$tree/.proof/gh"
  if PATH="$tree/.proof:$PATH" .githooks/pre-push.d/git.sh </dev/null >/dev/null 2>&1; then
    echo "GREEN git: it let a push to a closed pull request through"
    failed=1
  else
    echo "red git"
  fi
  rm -rf "$tree/.proof"
  git switch -q --detach
else
  echo "GREEN git: gh is not installed, so the guard skips every push"
  failed=1
fi
exit $failed
