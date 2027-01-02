#!/bin/sh
set -u

repo=$(git rev-parse --show-toplevel)
cd "$repo"
tree=$(mktemp -d "${TMPDIR:-/tmp}/novibe.XXXXXX")
rmdir "$tree"
git worktree add -q --detach "$tree" HEAD
[ -d node_modules ] && ln -s "$repo/node_modules" "$tree/node_modules"
default=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null) && default=${default#origin/}
[ -n "$default" ] || default=main
if ! git rev-parse -q --verify "refs/remotes/origin/$default" >/dev/null; then
  echo "note: there is no origin/$default yet; the code and phases guards skip every push, saying so, until there is one"
fi
# The guards compare with this stand-in for the remote, so that they judge the seeded fault alone, not all the branch adds.
proof=novibe-proof-$$
git update-ref "refs/remotes/$proof/main" HEAD
branch=novibe-proof-$$
trap 'cd "$repo"; git worktree remove --force "$tree"; git branch -q -D "$branch" 2>/dev/null; git update-ref -d "refs/remotes/$proof/main"' EXIT
cd "$tree"
failed=0

seed() {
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
    .githooks/pre-push.d/"$guard".sh "$proof" </dev/null >/dev/null 2>&1
  fi
  if [ $? -ne 0 ]; then
    echo "red $guard"
  else
    echo "GREEN $guard: it let the seeded fault through; is its tool installed?"
    failed=1
  fi
  git reset -q --hard HEAD
  git clean -qfdx -e node_modules
  git reset -q --hard "$start"
}

start=$(git rev-parse HEAD)
seed security "" sh -c 'echo KEY=1 > .env'
seed code "feat: seeded fault" sh -c 'printf "// a\n// b\n// c\n// d\n// e\nexport const z = 1;\n" > src/seeded-fault.ts'
seed phases "spec: seeded fault" sh -c 'echo seeded fault > src/seeded-fault.txt; printf "@id:seeded-fault\nFeature: Seeded fault\n\n  Scenario: One\n    Given a thing\n" > features/seeded-fault.feature'
seed gherkin "spec: seeded fault" sh -c 'printf "Feature: Seeded fault\n\n  Scenario: One\n    Given a thing\n" > features/seeded-fault.feature'
seed scenarios "spec: seeded fault" sh -c 'printf "@id:seeded-fault\nFeature: Seeded fault\n\n  Scenario: One\n    Given a thing\n" > features/seeded-fault.feature'
seed likec4 "arch: seeded fault" sh -c 'printf "model {\n  a = nokind \"A\"\n}\n" > docs/architecture/seeded-fault.c4'
seed madr "arch: seeded fault" sh -c 'echo "# seeded fault" > docs/adrs/seeded-fault.md'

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
# A branch's own hook must not run when it is checked out, once the hooks are turned on as in settings.json.
clone=$tree.clone
git clone -q --no-hardlinks "$repo" "$clone"
(
  cd "$clone" || exit
  git update-ref refs/remotes/origin/main "$start"
  git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
  git switch -q --detach "$start"
  git show refs/remotes/origin/HEAD:.githooks/install.sh | sh || exit
  git switch -q -c seeded-fault
  printf '#!/bin/sh\ntouch "%s/ran"\n' "$clone" >.githooks/post-checkout
  chmod +x .githooks/post-checkout
  git add .githooks && git -c user.name=novibe -c user.email=novibe@localhost commit -qm "feat: seeded fault" --no-verify
  git switch -q --detach "$start" && git switch -q seeded-fault
  [ ! -e ran ] && [ -x "$(git config core.hooksPath)/pre-push" ]
)
if [ $? -eq 0 ]; then
  echo "red hooks"
else
  echo "GREEN hooks: a branch's own hook ran on checkout, or the hooks did not turn on"
  failed=1
fi
rm -rf "$clone"
exit $failed
