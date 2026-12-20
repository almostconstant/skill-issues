#!/usr/bin/env bash
set -euo pipefail
req="$(cd "$(dirname "$0")" && pwd)/skills/design-knowledge/scripts/req"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

cat > requirements.sdoc <<'SDOC'
[DOCUMENT]
TITLE: Lending

[GRAMMAR]
ELEMENTS:
- TAG: REQUIREMENT
  FIELDS:
  - TITLE: UID
    TYPE: String
    REQUIRED: True
  - TITLE: STATUS
    TYPE: SingleChoice(Draft, Current)
    REQUIRED: True
  - TITLE: DECISION
    TYPE: String
    REQUIRED: False
  - TITLE: SOURCE
    TYPE: String
    REQUIRED: True
  - TITLE: TITLE
    TYPE: String
    REQUIRED: True
  - TITLE: STATEMENT
    TYPE: String
    REQUIRED: True
  RELATIONS:
  - TYPE: Parent
    ROLE: DependsOn
    REVERSE_ROLE: Required by

[[SECTION]]
TITLE: Loans

[REQUIREMENT]
UID: LOAN-01
STATUS: Current
DECISION: D-7
SOURCE: Policy 4
TITLE: Standard loan
STATEMENT: When a reader borrows a book, the library must set the due date to 14 days after checkout.

[[SECTION]]
TITLE: Notices

[REQUIREMENT]
UID: MSG-01
STATUS: Draft
SOURCE: Proposal 2
TITLE: Reminder
STATEMENT: The library must send the reader a reminder two days before the due date.
RELATIONS:
- TYPE: Parent
  VALUE: LOAN-01
  ROLE: DependsOn

[[/SECTION]]

[[/SECTION]]
SDOC

"$req" validate
"$req" overview | grep -F 'Loans / Notices'
"$req" get LOAN-01 --source | grep -F 'DECISION: D-7'
"$req" list --type requirement --section loans | grep -F 'MSG-01'
result=$("$req" search 'PROPOSAL' --section notices)
[[ $result == MSG-01* && $result != *LOAN-01* && $result != *SOURCE:* ]]
for id in LOAN-01 MSG-01; do
    "$req" trace "$id" | grep -F 'MSG-01 --DependsOn--> LOAN-01'
done

reject() {
    if "$req" -f invalid.sdoc validate >log 2>&1; then
        echo 'Invalid specification passed validation' >&2
        exit 1
    fi
    grep -F "$1" log
}
grep -v '^DECISION:' requirements.sdoc >invalid.sdoc
reject 'requires DECISION'
awk '{sub(/STATUS: Current/, "STATUS: Draft"); print}' requirements.sdoc >invalid.sdoc
reject 'omit DECISION'
awk '{sub(/VALUE: LOAN-01/, "VALUE: MISSING"); print}' requirements.sdoc >invalid.sdoc
reject MISSING
