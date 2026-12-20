# skill-issues

Personal agent skills. Each directory under `skills/` contains a `SKILL.md`
entry point and any supporting files.

| Skill | Purpose |
| --- | --- |
| [beads](skills/beads/SKILL.md) | Track realm and province tasks with Beads. Requires a Monarch realm environment and Beads. |
| [design-knowledge](skills/design-knowledge/SKILL.md) | Keep design explanations in prose. Define precise rules inline or in one shared specification. Optional [StrictDoc template](skills/design-knowledge/templates/requirements.sdoc) and [query tool](skills/design-knowledge/scripts/req) (`uv`). |
| [design-knowledge-review](skills/design-knowledge-review/SKILL.md) | Request an independent, read-only review of design records or a conversion. User-invoked only. Uses `subagents`. |
| [git](skills/git/SKILL.md) | Select worktrees and manage Git safety and housekeeping. Uses `git-commit`. |
| [git-commit](skills/git-commit/SKILL.md) | Make focused, scope-based commits. |
| [pi-durable](skills/pi-durable/SKILL.md) | Look up the public API of `@earendil-works/pi-durable`. See its version record before use. |
| [python](skills/python/SKILL.md) | Follow project Python conventions, defaulting to uv. |
| [subagents](skills/subagents/SKILL.md) | Delegate work to Pi subagents with persistent sessions. Includes a Bash runner and tests. |

Keep each skill's supporting files together. Preserve sibling paths for
`git` and `git-commit`, and for `design-knowledge` and `design-knowledge-review`.
See individual skills for prerequisites and usage.

Third-party skills imported into the source workspace are not included here.

## Optional StrictDoc specification

For a new shared specification, copy `skills/design-knowledge/templates/requirements.sdoc`.
It contains a grammar, not example rules. Group requirements by section.
Use `SOURCE` for evidence and `DECISION` for the ID approving a Current revision.
Draft requirements omit `DECISION`. Use `DependsOn` only for actual prerequisites.

Run `skills/design-knowledge/scripts/req -f PATH` followed by a command, for example
`overview`, `list --section 'Loans / Notices'`, `get LOAN-01 --source`, `search "due date"`,
`trace D-7` or `validate`. The default path is `requirements.sdoc`.
`trace` follows direct relations and `DECISION` fields in either direction.
Use `search D-7 --source` to also find prior decisions cited in `SOURCE`.
The tool summarizes identified records, not surrounding prose. It checks the
template's conventions and internal relation and decision targets, not human
approval or meaning. For other field layouts, use the project's tools.

## Sync to a skills directory

This repository is the source of truth for its skills. Edit skills here, merge
to `main`, then sync from a clean `main` checkout. Do not edit installed
copies; put changes back into this repository first.

Pass the target skills root directly. No realm layout or Monarch environment
variables are required. The sync mirrors this repository's `skills/` into
`<target-skills-root>/skill-issues/`. Nesting is preserved:
`skills/group/example/` here becomes
`<target-skills-root>/skill-issues/group/example/`. New skills need no script
changes. Install only one copy of each skill name; nesting does not rename it.

Requires Bash, Git, rsync, tar, and standard Unix utilities. The target skills
root must already be a real directory. Preview changes first:

```sh
bash sync-skills.sh /absolute/path/to/agent-skills
bash sync-skills.sh --apply /absolute/path/to/agent-skills
```

For a Monarch realm, pass its skills directory, not its realm root:
`bash sync-skills.sh "$MONARCH_REALM_ROOT/skills"`.

The default is a dry run. `--apply` overwrites files and deletes stale files
only inside `<target-skills-root>/skill-issues/`. Other directories, including `matt/`,
`marimo/`, and `marimo-pair/`, are left alone. Source and target namespace
must contain no symlinks. Ignored or untracked files in the source checkout
also block syncing.

### Conflict guard

`<target-skills-root>/.skill-issues-revision` records the last installed source
commit. Keep that commit available in source history. Before any write, the
script checks the complete namespace against that commit. Local content or
permission changes, additions, and deletions block syncing unless the namespace
already matches the current source exactly. On first installation, an existing
namespace must already match source; unknown contents are never overwritten.

Resolve conflicts by preserving local work, then either restoring the installed
namespace to the recorded revision or incorporating the local changes into this
repository and merging to `main`. The latter works once the complete installed
namespace matches source. Retry the dry run after resolution. There is no force
flag. Do not delete the revision file to bypass conflicts.

The sync does not pull, push, or commit. Review the target changes. If the
target is Git-managed, commit the installed namespace and revision file together. Copies are
independent; rerun sync after source updates. Sync is not atomic: if rsync
fails, the revision stays unchanged but installed files may be partly updated.
Preserve and inspect those files, then restore the recorded installation or
complete it to match source before retrying.

On Nix, if rsync is not on `PATH`, run the same commands inside
`nix-shell -p rsync`.

## Checks

Run the offline tests:

```sh
bash test-sync-skills.sh
bash skills/subagents/scripts/test-run.sh
```

For the optional requirements tool, run `bash test-req.sh`. It uses
`uv` to run StrictDoc 0.33.1 and may download it on first use.

## License

[MIT](LICENSE).
