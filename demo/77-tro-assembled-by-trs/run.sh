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

title "tro-checks  ·  demo 77: tro-assembled-by-trs (Tier 6 - STANDALONE-TRO)"

show "expectation met at version trace-main: the TRO defines its TRS in place" \
    report_on instance-trs-in-place.jsonld trace-main

show "expectation met at version trace-main: the TRS is beside the TRO, which refers to it by @id" \
    report_on instance-trs-beside.jsonld trace-main

show "expectation met at version trace-main: the TRO refers to its TRS by @id, and trs-defined reports that no TRS is defined" \
    report_on instance-trs-missing.jsonld trace-main

show "expectation unmet at version trace-2026-04-19: the same TRS beside the TRO, which April does not allow" \
    report_on instance-trs-beside-april.jsonld trace-2026-04-19

exit 0
