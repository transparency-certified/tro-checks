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

title "tro-checks  ·  demo 65: tro-signing-mechanism-present (Tier 6 - STANDALONE-TRO)"

show "expectation met at version trace-main: the TRO names trov:X509CMSSigning as its signing mechanism" \
    report_on instance-mechanism-named.jsonld trace-main

show "expectation unmet at version trace-main: the TRO names no signing mechanism" \
    report_on instance-mechanism-absent__trace-main.jsonld trace-main

show "no such expectation at version trace-2026-04-19: the same TRO meets the tier" \
    report_on instance-mechanism-absent.jsonld trace-2026-04-19

exit 0
