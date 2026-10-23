---
name: git-commit
description: Make focused scope-based git commits. Use when committing changes.
---

# git-commit

Format:

```text
<scope>: <imperative summary>

<body: 1–3 lines explaining why, boundaries, or follow-up;
required unless trivial and mechanical>

<optional footer>
```

Rules:

- Body required for behavior, safety, bugfix, and checklist-chunk commits.
  Otherwise omit only for trivial mechanical changes.
- Choose a short lowercase scope for the smallest meaningful area changed;
  product/code scopes are dynamic. No Conventional Commit prefixes (`feat:`, `fix:`, etc.).
- Reserved scopes:
  - `spec`: normative specs
  - `doc`: explanatory docs
  - `skill`: agent skills
  - `harness`: AI agent harness/config/prompts
  - `tooling`: dev tooling, ignore files, CI, lint/test/type-check config
  - `deps`: dependency manifests/lockfiles
  - `test`: independent test-only changes
- Split commits by scope and rationale. Keep reserved-scope changes separate
  from product/code unless inseparable.
- Keep tests with the implementation they validate; use `test` only for
  independent test changes.
- Stage only intended files, including related renames/moves. Review the staged
  diff. Never commit secrets, caches, logs, or external tool state. Run relevant
  checks before committing; verify clean/expected status afterward.

Examples:

```text
spec: define error envelope
cli: validate selected root
tooling: ignore generated caches
skill: clarify commit scoping
```
