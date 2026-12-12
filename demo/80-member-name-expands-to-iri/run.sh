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

title "tro-checks  ·  demo 80: member-name-expands-to-iri (Tier 3 - TRACE-PERMISSIBLE-JSON-LD)"

show "expectation met: every member name is a keyword or expands to an IRI" \
    report_on instance-names-expand.jsonld

show "expectation unmet: author and note are bare names the @context does not define, so a processor drops them" \
    report_on instance-bare-names.jsonld

show "expectation unmet: the @context maps author to null, so a processor drops it" \
    report_on instance-term-mapped-to-null.jsonld

exit 0
