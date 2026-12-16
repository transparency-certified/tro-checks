#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier STANDALONE-TRO --target-version "$2" --compact --candidate "$1" --report "tmp/${1%.jsonld}__$2.md"
    echo
    cat "tmp/${1%.jsonld}__$2.md"
}

title "tro-checks  ·  demo 67: tro-arrangements-present (Tier 6 - STANDALONE-TRO)"

show "expectation met at version trace-main: the TRO has one arrangement, in an array" \
    report_on instance-arrangement-present.jsonld trace-main

show "expectation unmet at version trace-main: the TRO has no trov:hasArrangement" \
    report_on instance-arrangements-absent__trace-main.jsonld trace-main

show "expectation unmet at version trace-main: the TRO's trov:hasArrangement is an empty array" \
    report_on instance-arrangements-empty.jsonld trace-main

show "no such expectation at version trace-2026-04-19: the TRO with no trov:hasArrangement meets the tier" \
    report_on instance-arrangements-absent.jsonld trace-2026-04-19

exit 0
