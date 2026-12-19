---
name: design-knowledge
description: Capture and maintain design knowledge from conversations and documents. Link definitions, open questions, decisions, requirements and examples.
---

# Design knowledge

Follow the project schema (StrictDoc: the `.sdoc` grammar). Otherwise require:
`Type | ID | Status | Title | Statement | Source | [Decision] | Links`.
Store each link once.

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
Preserve history. Never reuse retired IDs. Check affected links and rules yourself.
For [document conversion](conversion.md), trace claims both ways.
