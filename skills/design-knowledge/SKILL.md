---
name: design-knowledge
description: Capture design knowledge from conversations and documents. Maintain definitions, questions, decisions and requirements inline or in a shared specification.
---

# Design knowledge

Explain the design in ordinary prose. Give a rule, limit, boundary or definition
an ID when it needs precise wording, independent review or reuse. Keep rationale
and examples in prose unless they need independent tracking.

Follow the project's layout. Otherwise embed local rules beside the explanation.
For rules shared across documents or subsystems, prefer one requirements file
with sections by topic. Reference the same ID from prose instead of maintaining
another copy. Keep IDs stable when moving rules.

Follow the project schema. Otherwise use these fields, one row per record:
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
For [document conversion](conversion.md), trace the selected rules both ways.

For StrictDoc, query the relevant ID or section first. Use project tools or
this skill’s [scripts/req](scripts/req) with `-f PATH` (requires `uv`; see `--help`).
