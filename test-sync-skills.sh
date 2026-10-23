#!/usr/bin/env bash
set -euo pipefail

script=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/sync-skills.sh
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
repo="$tmp/source repo"
skills_root="$tmp/custom agent directory"
target="$skills_root/skill-issues"
state="$skills_root/.skill-issues-revision"
mkdir -p "$repo/skills/group/nested/scripts" "$repo/skills/flat" "$skills_root/matt" "$skills_root/git"
git init -q -b main "$repo"
git -C "$repo" config user.name 'Sync Test'
git -C "$repo" config user.email 'sync-test@example.invalid'
cp "$script" "$repo/sync-skills.sh"
printf 'nested\n' > "$repo/skills/group/nested/SKILL.md"
printf 'flat\n' > "$repo/skills/flat/SKILL.md"
printf '#!/bin/sh\nexit 0\n' > "$repo/skills/group/nested/scripts/runner.sh"
chmod +x "$repo/skills/group/nested/scripts/runner.sh"
printf 'third party\n' > "$skills_root/matt/sentinel"
printf 'outside namespace\n' > "$skills_root/git/sentinel"
git -C "$repo" add .
git -C "$repo" commit -qm 'Fixture'
cp -a "$skills_root/matt" "$tmp/matt"
cp -a "$skills_root/git" "$tmp/git"
run() { bash "$repo/sync-skills.sh" "$@" "$skills_root"; }
reject() {
  rm -rf -- "$tmp/before"
  cp -a "$skills_root" "$tmp/before"
  if run --apply > "$tmp/error" 2>&1; then
    printf 'Expected sync refusal.\n' >&2; exit 1
  fi
  grep -Fq "$1" "$tmp/error"
  diff -r "$tmp/before" "$skills_root"
}

# First preview writes nothing; first apply preserves nesting and executable bits.
run > "$tmp/preview"
[[ ! -e $target && ! -e $state ]]
[[ ! -e $skills_root/skills ]]
run --apply > "$tmp/apply"
diff -r "$repo/skills" "$target"
[[ -x $target/group/nested/scripts/runner.sh ]]
[[ $(< "$state") == "$(git -C "$repo" rev-parse HEAD)" ]]
run > "$tmp/preview"
! grep -Eq '^[<>ch.*]' "$tmp/preview"

# New upstream commit adds, changes, moves, and removes nested skill files.
printf 'updated\n' > "$repo/skills/group/nested/SKILL.md"
rm "$repo/skills/group/nested/scripts/runner.sh"
mkdir "$repo/skills/deeper"
mv "$repo/skills/flat" "$repo/skills/deeper/renamed"
git -C "$repo" add -A
git -C "$repo" commit -qm 'Update and move skills'
cp "$state" "$tmp/old-revision"
run > "$tmp/preview"
cmp "$state" "$tmp/old-revision"
[[ -f $target/group/nested/scripts/runner.sh ]]
run --apply > "$tmp/apply"
diff -r "$repo/skills" "$target"
[[ ! -e $target/flat && ! -e $target/group/nested/scripts/runner.sh ]]

# Local edits, additions, deletions, and mode changes must block all writes.
printf 'local edit\n' >> "$target/group/nested/SKILL.md"
reject 'Conflict:'
cp "$repo/skills/group/nested/SKILL.md" "$target/group/nested/SKILL.md"
printf 'unowned\n' > "$target/extra"
reject 'Conflict:'
rm "$target/extra"
rm "$target/group/nested/SKILL.md"
reject 'Conflict:'
cp "$repo/skills/group/nested/SKILL.md" "$target/group/nested/SKILL.md"
chmod +x "$target/group/nested/SKILL.md"
reject 'Conflict:'
chmod -x "$target/group/nested/SKILL.md"
ln -s "$tmp/matt" "$target/link"
reject 'Target skills contain symlinks'
rm "$target/link"

# Resolving an installed edit in source permits sync and advances the baseline.
printf 'resolved\n' >> "$target/group/nested/SKILL.md"
cp "$target/group/nested/SKILL.md" "$repo/skills/group/nested/SKILL.md"
git -C "$repo" add .
git -C "$repo" commit -qm 'Resolve installed edit in source'
run --apply > "$tmp/resolved"
[[ $(< "$state") == "$(git -C "$repo" rev-parse HEAD)" ]]

printf 'dirty\n' >> "$repo/skills/group/nested/SKILL.md"
reject 'clean checkout'
git -C "$repo" restore skills/group/nested/SKILL.md
printf 'untracked\n' > "$repo/untracked"
reject 'clean checkout'
rm "$repo/untracked"
printf 'ignored\n' >> "$repo/.git/info/exclude"
printf 'ignored\n' > "$repo/ignored"
reject 'clean checkout'
rm "$repo/ignored"
git -C "$repo" switch -qc topic
reject 'requires main'
git -C "$repo" switch -q main
cp "$state" "$tmp/revision"
printf 'invalid\n' > "$state"
reject 'Invalid sync revision'
cp "$tmp/revision" "$state"

# Without a baseline, existing namespace contents require exact source identity.
rm "$state"
printf 'collision\n' > "$target/extra"
reject 'Conflict:'
rm "$target/extra"
run --apply > "$tmp/adopted"
diff -r "$repo/skills" "$target"
diff -r "$tmp/matt" "$skills_root/matt"
diff -r "$tmp/git" "$skills_root/git"
printf 'Sync tests passed: nesting, dry run, updates, moves, stale deletion, isolation, permissions, conflict resolution, adoption, clean-main and symlink guards.\n'
