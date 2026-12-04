#!/bin/sh
set -eu

root=${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}
version=$(sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json")
tag="v$version"
release=$(mktemp -d "${TMPDIR:-/tmp}/novibe.XXXXXX")
trap 'rm -rf "$release"' EXIT

curl -fsSL "https://codeload.github.com/novibe-org/novibe/tar.gz/refs/tags/$tag" |
  tar -xz -C "$release" --strip-components=1

cat >"$release/.claude/settings.json" <<JSON
{
  "extraKnownMarketplaces": {
    "nv-plugins": {
      "source": { "source": "github", "repo": "novibe-org/novibe", "ref": "$tag" }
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
            "command": "git -C \\"\${CLAUDE_PROJECT_DIR}\\" config core.hooksPath .githooks"
          }
        ]
      }
    ]
  }
}
JSON

place() {
  if [ ! -e "$1" ]; then
    mkdir -p "$(dirname "$1")"
    cp -p "$release/$1" "$1"
    echo "added $1"
  elif cmp -s "$release/$1" "$1"; then
    echo "kept $1"
  else
    echo "differs $1"
  fi
}

echo "release $tag"
for file in $(cd "$release" && find .githooks -type f | sort); do
  place "$file"
done
place .gherkin-lintrc
place .madrlintrc.json
place .github/workflows/security-audit.yml
place .github/workflows/architecture-diff.yml
place .claude/settings.json
place .novibe.yml
git config core.hooksPath .githooks
