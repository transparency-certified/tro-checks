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

title "tro-checks  ·  demo 91: disclaimer and limitations (Tier 7 - STANDALONE-TRO)"

show "expectation met: the TRS has a disclaimer, two limitations and a schema:url" \
    report_on instance-disclaimer-and-limitations.jsonld

show "expectation met: one limitation, written as an array" \
    report_on instance-one-limitation.jsonld

show "expectation unmet: one limitation, written as a string instead of an array" \
    report_on instance-limitation-string.jsonld

show "expectation unmet: the disclaimer is written as an array" \
    report_on instance-disclaimer-array.jsonld

show "expectation unmet: a TRP, not the TRS, has a trov:disclaimer" \
    report_on instance-disclaimer-on-trp.jsonld

show "expectation unmet: the TRO, not the TRS, has a trov:limitation" \
    report_on instance-limitation-on-tro.jsonld

show "expectation unmet: one limitation is a number, not a string" \
    report_on instance-limitation-number.jsonld

exit 0
