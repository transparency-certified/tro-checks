#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier STANDALONE-TRO --target-version trace-main --compact --candidate "$1" --report "tmp/${1%.jsonld}.md"
    echo
    cat "tmp/${1%.jsonld}.md"
}

title "tro-checks  ·  demo 74: performance-attribute-warranted (Tier 6 - STANDALONE-TRO)"

show "expectation met: the performance attribute has a trov:warrantedBy" \
    report_on instance-warranted.jsonld

show "expectation unmet: the performance attribute has no trov:warrantedBy" \
    report_on instance-unwarranted.jsonld

exit 0
