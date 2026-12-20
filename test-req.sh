#!/usr/bin/env bash
set -euo pipefail
skill="$(cd "$(dirname "$0")" && pwd)/skills/design-knowledge"
req="$skill/scripts/req"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

cp "$skill/templates/requirements.sdoc" .
"$req" validate
cat >> requirements.sdoc <<'SDOC'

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
SOURCE: Proposal 2; prior decision D-8
TITLE: Reminder
STATEMENT: The library must send the reader a reminder two days before the due date.
RELATIONS:
- TYPE: Parent
  VALUE: LOAN-01
  ROLE: DependsOn

[[/SECTION]]

[[/SECTION]]

[[SECTION]]
TITLE: Holds

[[SECTION]]
TITLE: Notices

[REQUIREMENT]
UID: HOLD-01
STATUS: Draft
SOURCE: Proposal 3
TITLE: Expiring hold
STATEMENT: The library must send the reader a reminder one day before a hold expires.

[[/SECTION]]

[[/SECTION]]
SDOC

"$req" validate
"$req" overview | grep -F 'Loans / Notices'
"$req" get LOAN-01 --source | grep -F 'DECISION: D-7'
result=$("$req" list --type requirement --section loans)
[[ $result == *MSG-01* && $result != *HOLD-01* ]]
result=$("$req" list --section Notices)
[[ $result == *'Loans / Notices'* && $result == *'Holds / Notices'* ]]
result=$("$req" search 'PROPOSAL' --section 'Loans / Notices')
[[ $result == MSG-01* && $result != *HOLD-01* && $result != *SOURCE:* ]]
if "$req" list --type question >log 2>&1; then exit 1; fi
grep -F 'No matching records' log
"$req" trace D-7 | grep -F 'LOAN-01 --DECISION--> D-7'
"$req" search D-7 | grep -F LOAN-01
"$req" search D-8 --source | grep -F 'prior decision D-8'
if "$req" trace D-8 >log 2>&1; then exit 1; fi
grep -F 'search D-8 --source' log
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

awk '/^TITLE: Loans$/{print "UID: SEC-01"} {sub(/VALUE: LOAN-01/, "VALUE: SEC-01"); print}' requirements.sdoc >invalid.sdoc
reject 'MSG-01: DependsOn must target a REQUIREMENT, got SEC-01'
if "$req" -f invalid.sdoc trace MSG-01 >log 2>&1; then exit 1; fi
grep -F 'DependsOn must target a REQUIREMENT' log
awk '{sub(/^DECISION: D-7$/, "DECISION: [LINK: LOAN-01]"); print}' requirements.sdoc >invalid.sdoc
reject 'LOAN-01: invalid decision target LOAN-01'

awk '{sub(/^TITLE: Notices$/, "TITLE: Email / SMS"); print}' requirements.sdoc >channels.sdoc
"$req" -f channels.sdoc list --section 'Email / SMS' | grep -F MSG-01
"$req" -f channels.sdoc list --section 'Loans / Email / SMS' | grep -F MSG-01
for title in Email 'Loans / Email'; do
    if "$req" -f channels.sdoc list --section "$title" >log 2>&1; then exit 1; fi
    grep -F 'No matching records' log
done

# No special grammar: StrictDoc permits prose and an unidentified requirement.
cat >invalid.sdoc <<'SDOC'
[DOCUMENT]
TITLE: Lending

[TEXT]
STATEMENT: Introductory prose.

[REQUIREMENT]
TITLE: Loan limit
STATEMENT: The library must limit each reader to ten loans.
SDOC
reject 'Loan limit: missing UID'
awk '/^\[REQUIREMENT\]/{print; print "UID: LOAN-01"; next} 1' invalid.sdoc >with-id.sdoc
mv with-id.sdoc invalid.sdoc
reject 'missing template fields SOURCE, STATUS'
awk '{gsub(/SOURCE/, "SCOPE"); print}' requirements.sdoc >invalid.sdoc
reject 'unsupported fields SCOPE'

# A compatible project can also link to a decision in the same file.
awk '
/^- TAG: REQUIREMENT/ {
    print "- TAG: DECISION\n  FIELDS:\n  - TITLE: UID\n    TYPE: String\n    REQUIRED: True"
}
/^TITLE: Loans$/ {
    print $0 "\n\n[DECISION]\nUID: D-7"
    next
}
{sub(/^DECISION: D-7$/, "DECISION: [LINK: D-7]"); print}
' requirements.sdoc >linked.sdoc
"$req" -f linked.sdoc validate
for id in LOAN-01 D-7; do
    "$req" -f linked.sdoc trace "$id" | grep -F 'LOAN-01 --DECISION--> D-7'
done
