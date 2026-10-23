---
name: git
description: Manage Git repository safety and housekeeping. Use when selecting worktrees, cleaning branches, or planning destructive Git operations.
---

# Git work

- Before changes, confirm repo/worktree with
  `git rev-parse --show-toplevel` and `git status --short --branch`.
- Give each repository task a separate branch and worktree.
- Use [git-commit](../git-commit/SKILL.md) when committing; it owns staging,
  commit checks, scope, and message format.

## Housekeeping

- Clean up only when requested. Confirm the retained integration branch
  (`main` unless the repository uses another) and inspect branch history and
  `git worktree list` before selecting items to remove. Keep the integration
  branch, current worktree, and worktrees still in use.
- For each candidate, verify its tip is an ancestor of the retained integration
  branch with `git merge-base --is-ancestor`. Verify any associated worktree
  has no tracked changes or untracked files, and inspect ignored files before
  removing the worktree so local-only data survives.
- For clean, unused worktrees and branches verified above, remove the worktree
  with `git worktree remove`, then the branch with `git branch -d`. No Git
  bundles, backup branches, or archives are needed: the retained branch preserves
  the commits, even if the deleted branch was never pushed. Investigate command
  refusals instead of adding force flags.
- If a worktree contains local-only work, stop and report it. Leave that work
  intact until the user decides how to handle it; do not stash or commit it
  automatically to make cleanup possible.
- If ancestry fails, report the branch for review. Squash/rebase merges need
  separate verification; a failed ancestry check alone proves neither that work
  is lost nor that deletion is safe.
- Reset, clean, force-push, and deletion of work not preserved by retained refs
  require explicit authorization. Identify what would be lost and agree whether
  to retain, back up, or intentionally discard it. Backups serve an identified
  preservation need, not routine housekeeping.
- Distinguish stale remote-tracking refs from remote branches. Prune stale refs
  only within requested cleanup scope; remote branch deletion requires explicit
  authorization.
- Report removed items and retained candidates with reasons.
