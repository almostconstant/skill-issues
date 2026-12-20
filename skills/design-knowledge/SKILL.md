---
name: design-knowledge
description: Capture design knowledge from conversations and documents. Maintain definitions, questions, decisions and requirements inline or in a shared specification.
---

# Design knowledge

Explain the design in ordinary prose. Give a rule, limit, boundary or definition
an ID when it needs precise wording, independent review or reuse. Keep rationale
and examples in prose unless they need independent tracking.

Follow project conventions. Otherwise:
- **Local:** embed the ID, status and sentence beside the explanation.
  Cite the source and any approval inline or in the surrounding text.
- **Shared across documents or subsystems:** prefer one requirements file
  with sections by topic. Reference the same ID from prose. Keep IDs on moves.

Before [converting documents or extracting existing rules](conversion.md),
check source authority. Trace selected rules both ways.

For separate records without a project schema, use one row per record:
`Type | ID | Status | Title | Statement | Source | [Decision] | Links`.
Cite the source by reference rather than copying the rule. Store each link once.

- **Requirement:** one independently changeable rule. Link only questions
  it answers, definitions it uses and rules it depends on.
- **Definition:** term, meaning and scope.
- **Question:** one choice. Keep the decision when resolved.
- **Decision:** who agreed to what, when and why.
- **Example:** case and outcome. Link the illustrated rule.

For requirements only, use `[actor] must [action].` alone or after one prefix:
`When [event],` · `While [state],` · `Where [feature exists],`
`If [problem], then` · `While [state], when [event],`
`must not` prohibits; `may` permits. Preserve limits and exceptions.
Record ambiguous “should” as an Open question, not a duty.

- Draft / Open: omit `DECISION`. Cite prior decisions in `SOURCE`.
- Current / Resolved: `DECISION` = ID approving this revision or answer.

Keep requirements Draft until a human approves the exact revision. Amend the last approved
revision under the same ID. Ask if the baseline is unclear.
Preserve history. Never reuse retired IDs. Check affected rules, references and
examples yourself. Search for unlinked restatements too.

**Optional StrictDoc:** start a new specification with [requirements.sdoc](templates/requirements.sdoc).
Use `[[SECTION]]` and `[[/SECTION]]` for topics. Query by ID or section;
run [scripts/req](scripts/req) `-f PATH validate` after edits (requires `uv`; see `--help`).
The tool summarizes template fields only. For other schemas use project tools or read the source.
