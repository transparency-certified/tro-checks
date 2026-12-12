#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier TRACE-PERMISSIBLE-JSON-LD --target-version trace-main --compact --candidate "$1" --report "tmp/${1%.jsonld}.md"
    echo
    cat "tmp/${1%.jsonld}.md"
}

title "tro-checks  ·  demo 81: member-prefix-defined (Tier 3 - TRACE-PERMISSIBLE-JSON-LD)"

show "expectation met: every compact member name uses a prefix the @context defines" \
    report_on instance-prefixes-declared.jsonld

show "expectation unmet: dc:title uses the prefix dc, which the @context does not define" \
    report_on instance-undeclared-prefix.jsonld

exit 0
