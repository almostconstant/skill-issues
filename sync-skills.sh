#!/usr/bin/env bash
set -euo pipefail

fail() { printf '%s\n' "$*" >&2; exit 1; }
apply=0
if [[ ${1:-} == --apply ]]; then apply=1; shift; fi
if [[ $# != 1 || -z $1 || $1 == -* ]]; then
  printf 'Usage: bash %s [--apply] <realm-root>\n' "$0" >&2
  exit 2
fi
for command in git rsync tar; do
  command -v "$command" > /dev/null || fail "Required command not found: $command"
done
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
[[ $(git -C "$repo" rev-parse --show-toplevel) == "$repo" ]] || fail 'Script must be at repository root.'
[[ $(git -C "$repo" branch --show-current) == main ]] || fail 'Sync requires main.'
status=$(git -C "$repo" status --porcelain --untracked-files=all --ignored) || fail 'Cannot inspect source checkout.'
[[ -z $status ]] || fail 'Sync requires a clean checkout (including ignored files).'
revision=$(git -C "$repo" rev-parse HEAD)
source="$repo/skills"
[[ -d $source && ! -L $source ]] || fail 'Source skills/ must be a real directory.'
links=$(find "$source" -type l -print) || fail 'Cannot inspect source skills.'
[[ -z $links ]] || fail 'Source skills contain symlinks.'
[[ -n $(find "$source" -type f -name SKILL.md -print -quit) ]] || fail 'No source skills found.'

realm=$(cd -- "$1" && pwd -P)
[[ -d $realm/skills && ! -L $realm/skills ]] || fail 'Realm skills/ must be an existing directory, not a symlink.'
target="$realm/skills/skill-issues"
state="$realm/skills/.skill-issues-revision"
[[ $target != "$repo" && $target != "$repo/"* && $repo != "$target/"* ]] || fail 'Source repository and target must not overlap.'
[[ ! -L $target && ( ! -e $target || -d $target ) ]] || fail 'Target namespace must be a real directory or absent.'
[[ ! -L $state && ( ! -e $state || -f $state ) ]] || fail 'Invalid sync revision file.'
if [[ -d $target ]]; then
  links=$(find "$target" -type l -print) || fail 'Cannot inspect target skills.'
  [[ -z $links ]] || fail 'Target skills contain symlinks.'
fi

tmp=$(mktemp -d)
state_tmp=
trap 'rm -rf -- "$tmp"; if [[ -n $state_tmp ]]; then rm -f -- "$state_tmp"; fi' EXIT
if [[ -f $state ]]; then
  previous=$(< "$state")
  [[ $previous =~ ^[0-9a-f]{40,64}$ ]] || fail 'Invalid sync revision.'
  git -C "$repo" cat-file -e "$previous^{commit}" || fail 'Previous sync commit unavailable; restore source history before syncing.'
  git -C "$repo" archive "$previous" skills | tar -x -C "$tmp"
fi

matches() {
  local reference=$1 changes
  if [[ ! -e $reference || ! -e $target ]]; then
    [[ ! -e $reference && ! -e $target ]]; return
  fi
  # Ignore timestamps, but detect content, permissions, additions and deletions.
  changes=$(rsync -rlpc --delete --dry-run --itemize-changes -- "$reference/" "$target/") || fail 'Cannot compare installed skills.'
  [[ -z $changes ]]
}
# Existing copies must match the last install or an already-resolved source.
if ! matches "$tmp/skills" && ! matches "$source"; then
  fail 'Conflict: skills/skill-issues differs from both last sync and source. Resolve before syncing.'
fi

options=(-rltp --checksum --delete --itemize-changes)
if [[ $apply == 0 ]]; then
  options+=(--dry-run)
  printf 'Dry run; use --apply after reviewing changes.\n'
fi
printf 'Sync %s -> %s\n' "$source" "$target"
rsync "${options[@]}" -- "$source/" "$target/"
if [[ $apply == 1 ]]; then
  # Advance baseline only after rsync succeeds; commit it with installed skills.
  state_tmp=$(mktemp "$realm/skills/.skill-issues-revision.XXXXXX")
  printf '%s\n' "$revision" > "$state_tmp"
  mv -- "$state_tmp" "$state"
  state_tmp=
else
  printf 'Would record source commit %s in %s\n' "$revision" "$state"
fi
