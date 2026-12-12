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

title "tro-checks  ·  demo 88: custom-term-entry-identified (Tier 6 - STANDALONE-TRO)"

show "expectation met: the trov:customTerm entry has an @id, ex:CanLogAudits" \
    report_on instance-entry-identified.jsonld

show "expectation unmet: the trov:customTerm entry has an rdfs:subClassOf but no @id" \
    report_on instance-entry-without-id.jsonld

exit 0
