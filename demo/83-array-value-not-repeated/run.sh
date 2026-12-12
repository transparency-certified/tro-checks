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

title "tro-checks  ·  demo 83: array-value-not-repeated (Tier 3 - TRACE-PERMISSIBLE-JSON-LD)"

show "expectation met: no array holds a value twice" \
    report_on instance-values-distinct.jsonld

show "expectation unmet: the TRO's trov:hasAttribute holds the same attribute twice" \
    report_on instance-attribute-twice.jsonld

exit 0
