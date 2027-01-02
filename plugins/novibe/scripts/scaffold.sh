#!/bin/sh
set -eu

root=${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
version=$(sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json")
installed=$(cat .githooks/VERSION 2>/dev/null || true)
release=$(mktemp -d "${TMPDIR:-/tmp}/novibe.XXXXXX")
previous=$(mktemp -d "${TMPDIR:-/tmp}/novibe.XXXXXX")
trap 'rm -rf "$release" "$previous"' EXIT

fetch() {
  curl -fsSL "https://codeload.github.com/novibe-org/novibe/tar.gz/refs/tags/v$1" |
    tar -xz -C "$2" --strip-components=1
  turn_on=$(sed -n 's/^ *"command": //p' "$2/.claude/settings.json")
  cat >"$2/.claude/settings.json" <<JSON
{
  "extraKnownMarketplaces": {
    "nv-plugins": {
      "source": { "source": "github", "repo": "novibe-org/novibe", "ref": "v$1" }
    }
  },
  "enabledPlugins": {
    "novibe@nv-plugins": true
  },
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": $turn_on
          }
        ]
      }
    ]
  }
}
JSON
}

fetch "$version" "$release"
if [ -n "$installed" ] && [ "$installed" != "$version" ]; then
  fetch "$installed" "$previous"
fi

place() {
  if [ ! -e "$1" ]; then
    mkdir -p "$(dirname "$1")"
    cp -p "$release/$1" "$1"
    echo "added $1"
  elif cmp -s "$release/$1" "$1" || [ "$1" = .novibe.yml ]; then
    echo "kept $1"
  elif [ -e "$previous/$1" ] && cmp -s "$previous/$1" "$1"; then
    cp -p "$release/$1" "$1"
    echo "updated $1"
  else
    echo "differs $1"
  fi
  if git check-ignore -q "$1"; then
    echo "ignored $1: git ignores it, so it would never be committed; \`git check-ignore -v $1\` names the rule, and !$1 in .gitignore unignores it"
  fi
}

echo "release v$version${installed:+, installed v$installed}"
for file in $(cd "$release" && find .githooks -type f | sort); do
  place "$file"
done
place .gherkin-lintrc
place .madrlintrc.json
place .github/workflows/guards.yml
place .github/workflows/security-audit.yml
place .github/workflows/architecture-diff.yml
if ! grep -qs 'name: *test-results' .github/workflows/ci.yml; then
  echo "missing .github/workflows/ci.yml: write it, so that each run uploads the scenarios' results as the artifact test-results"
fi
place .claude/settings.json
place .novibe.yml
echo "the hooks run from the default branch: they turn on in the first session after this is merged"
