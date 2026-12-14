#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier TROV-TERMS-AND-VALUES-VALID --target-version trace-main --compact --candidate "$1" --report "tmp/${1%.jsonld}.md"
    echo
    cat "tmp/${1%.jsonld}.md"
}

title "tro-checks  ·  demo 69: multivalued-property-in-array (Tier 4 - TROV-TERMS-AND-VALUES-VALID)"

show "expectation met: every property that can hold several values is an array" \
    report_on instance-lists-in-arrays.jsonld

show "expectation unmet: trov:hasPerformance holds one performance, not in an array" \
    report_on instance-performance-not-in-array.jsonld

exit 0
