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

title "tro-checks  ·  demo 79: trs-reference-resolves-to-definition (Tier 6 - STANDALONE-TRO)"

show "expectation met: the TRO refers by @id to the TRS beside it" \
    report_on instance-reference-resolves.jsonld

show "expectation met: the TRO defines its TRS in place, so there is no reference to resolve" \
    report_on instance-trs-in-place.jsonld

show "expectation unmet: the TRO refers to https://other-trs.example.org/, but the TRS beside it is https://trs.example.org/demo/" \
    report_on instance-reference-to-another-trs.jsonld

exit 0
