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

title "tro-checks  ·  demo 68: singleton-property-not-in-array (Tier 4 - TROV-TERMS-AND-VALUES-VALID)"

show "expectation met: every property that can hold only one value is written as that value" \
    report_on instance-singletons-single.jsonld

show "expectation unmet: an artifact location's trov:path is written as an array of one" \
    report_on instance-path-in-array.jsonld

show "expectation unmet: a performance's @type is an array of one" \
    report_on instance-performance-types-array.jsonld

exit 0
