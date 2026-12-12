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

title "tro-checks  ·  demo 72: performance-conducted-by-trs (Tier 6 - STANDALONE-TRO)"

show "expectation met: the performance names its TRS" \
    report_on instance-conducted.jsonld

show "expectation unmet: the performance has no trov:wasConductedBy" \
    report_on instance-not-conducted.jsonld

exit 0
