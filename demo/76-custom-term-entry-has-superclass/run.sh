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

title "tro-checks  ·  demo 76: custom-term-entry-has-superclass (Tier 6 - STANDALONE-TRO)"

show "expectation met: the trov:customTerm entry names its superclass" \
    report_on instance-extends.jsonld

show "expectation unmet: the trov:customTerm entry has no rdfs:subClassOf" \
    report_on instance-extends-nothing.jsonld

exit 0
