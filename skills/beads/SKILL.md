---
name: beads
description: Track durable realm and province tasks with Beads. Use when creating, updating, or closing tasks, or checking task database backup and recovery procedures.
---

# Beads tasks

Use native Beads tasks when durable tracking helps. Small immediate actions do not need a task. Realm and province tasks share the realm database; do not create a province database or replace project backlogs.

## Select the realm database

Before any `bd` read or write, select the intended absolute realm root. In a shell where `MONARCH_REALM_ROOT` names that root, set `BEADS_DIR` explicitly. If it already names a different location, stop and inspect rather than changing targets:

```sh
: "${MONARCH_REALM_ROOT:?Select the intended realm root first}"
case "$MONARCH_REALM_ROOT" in
  /*) ;;
  *) printf '%s\n' 'Realm root must be absolute; stop.' >&2; exit 1 ;;
esac
target="${MONARCH_REALM_ROOT%/}/.beads"
if [ -n "${BEADS_DIR:-}" ] && [ "$BEADS_DIR" != "$target" ]; then
  printf '%s\n' 'BEADS_DIR selects a different location; stop and inspect.' >&2
  exit 1
fi
export BEADS_DIR="$target"
```

The realm environment supplies an up-to-date Beads version. Monarch sets no Beads version requirement. Confirm the selected database is the intended realm database and responds to `bd ping` before writing. If the target is wrong or the database or server fails, stop and report it. Do not initialize, upgrade, or repair a database as a side effect of task work. Do not rely on working-directory discovery.

## Choose type and scope

Choose the type by the intended outcome: `task` for general work, `bug` for a defect, `feature` for a new capability, `chore` for maintenance, and `decision` for an architecture decision record. Investigating a bug can stay in its bug ticket; split investigation from implementation only when separate tracking helps.

- Use `spike` for a timeboxed investigation. State the question, time limit, and expected evidence; finish with findings and recommended next steps.
- Use `epic` for a shared outcome requiring several independently trackable child tickets. Define scope and observable completion criteria, link the children, and add blocking dependencies only where work truly blocks. Verify the shared outcome before closing the epic; closed children alone are not proof.
- Keep single-ticket work flat.

## Record work

1. Search for existing work before creating a task. Give a new task a concise intended outcome, observable completion criteria, and enough context to act. Link sources instead of copying them; name the province when useful.
2. Record consequential progress, decisions, blockers, and results in the task or its comments. Preserve existing IDs, history, links, and metadata; do not rewrite old records to fit this guidance.
3. Verify the result against the intended outcome. Close with a useful native reason, or leave the remaining work clear. If a write fails or its result is uncertain, inspect the record and native history before retrying.

A task does not grant permission for risky or irreversible work. Seek applicable human approval before irreversible action.

## Backup and recovery

Use an absolute Dolt-native filesystem backup destination outside the realm root. Sync the backup and check its status. Prove restoration only against an explicitly disposable database before relying on the backup; verify that its target is not a live realm database or a symlink to one. `bd backup restore --force` can overwrite the selected database. Never test restoration against a live realm.

Back up at an idle point before risky database maintenance. If backup fails, preserve the prior backup and report the failure and database health. For uncertain writes, inspect native history before retrying. Use native Beads and Dolt recovery; do not edit or delete Dolt internal files or locks. Preserve physical corruption for inspection, then restore from a verified backup.
