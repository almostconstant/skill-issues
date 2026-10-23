# skill-issues

Personal agent skills. Each directory under `skills/` contains a `SKILL.md`
entry point and any supporting files.

| Skill | Purpose |
| --- | --- |
| [beads](skills/beads/SKILL.md) | Track realm and province tasks with Beads. Requires a Monarch realm environment and Beads. |
| [git](skills/git/SKILL.md) | Select worktrees and manage Git safety and housekeeping. Uses `git-commit`. |
| [git-commit](skills/git-commit/SKILL.md) | Make focused, scope-based commits. |
| [pi-durable](skills/pi-durable/SKILL.md) | Look up the public API of `@earendil-works/pi-durable`. See its version record before use. |
| [python](skills/python/SKILL.md) | Follow project Python conventions, defaulting to uv. |
| [subagents](skills/subagents/SKILL.md) | Delegate work to Pi subagents with persistent sessions. Includes a Bash runner and tests. |

Keep each skill's supporting files together. Keep `git` and `git-commit` as
siblings so their relative link resolves. See individual skills for prerequisites
and usage.

Third-party skills imported into the source workspace are not included here.

## Checks

Run the subagent runner's offline tests:

```sh
bash skills/subagents/scripts/test-run.sh
```

## License

[MIT](LICENSE).
