#!/usr/bin/env bash
# Bump the plugin's patch version and add a changelog entry for a skills sync.
#
# Claude Code only replaces an installed plugin's files when the version in
# .claude-plugin/plugin.json changes. Without a bump, a skills update reaches
# new installs only and existing installs keep the old skills.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

MANIFEST=".claude-plugin/plugin.json"
CHANGELOG="CHANGELOG.md"
REPO_URL="https://github.com/planetscale/claude-plugin"

OLD="$(jq -r '.version' "$MANIFEST")"
if [[ ! "$OLD" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
  echo "error: $MANIFEST version '$OLD' is not MAJOR.MINOR.PATCH" >&2
  exit 1
fi
NEW="${BASH_REMATCH[1]}.${BASH_REMATCH[2]}.$((BASH_REMATCH[3] + 1))"

if [ "$(head -n 1 "$CHANGELOG")" != "# Changelog" ]; then
  echo "error: $CHANGELOG does not start with '# Changelog'" >&2
  exit 1
fi

DATABASE_SKILLS_SHA="$(jq -r '."database-skills".sha[0:7]' .skills-versions.json)"
SKILLS_SHA="$(jq -r '."planetscale-skills".sha[0:7]' .skills-versions.json)"

TMP="$(mktemp -d)"
cleanup() {
  rm -rf "$TMP"
}
trap cleanup EXIT

jq --arg version "$NEW" '.version = $version' "$MANIFEST" > "$TMP/plugin.json"
cat "$TMP/plugin.json" > "$MANIFEST"

{
  printf '# Changelog\n\n'
  printf '## [%s](%s/compare/v%s...v%s) (%s)\n\n\n' "$NEW" "$REPO_URL" "$OLD" "$NEW" "$(date -u +%F)"
  printf '### Miscellaneous Chores\n\n'
  printf '* update vendored skills (database-skills `%s`, planetscale-skills `%s`)\n\n' "$DATABASE_SKILLS_SHA" "$SKILLS_SHA"
  tail -n +3 "$CHANGELOG"
} > "$TMP/CHANGELOG.md"
cat "$TMP/CHANGELOG.md" > "$CHANGELOG"

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "old_version=$OLD" >> "$GITHUB_OUTPUT"
  echo "new_version=$NEW" >> "$GITHUB_OUTPUT"
fi

echo "Bumped plugin version: $OLD -> $NEW"
