---
name: python
description: Use for any Python execution, tooling, dependency, or project work. Default to uv while respecting existing project conventions.
---

# Python work

- Follow existing project Python and dependency conventions; otherwise default to uv.
- Use `uv run python` for scripts instead of `python`/`python3`, unless project conventions require otherwise.
- In uv projects, use `uv run` for commands/tests (e.g. `uv run pytest`),
  `uv sync` for setup, and `uv add` for dependencies.
- Use `uvx <tool>` for one-off isolated Python tools.
- Avoid `pip`, manual `venv`/`virtualenv`, and system Python unless required by
  project conventions or explicitly requested.
- Scope dependency and lockfile changes to the task; leave unrelated dependencies alone.
