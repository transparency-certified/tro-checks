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

title "tro-checks  ·  demo 87: trov-element-identified (Tier 6 - STANDALONE-TRO)"

show "expectation met: every TROV element has an @id" \
    report_on instance-elements-identified.jsonld

show "expectation unmet: the artifact has an @type but no @id" \
    report_on instance-artifact-without-id.jsonld

show "expectation unmet: an artifact location has neither an @id nor an @type" \
    report_on instance-artifact-location-bare.jsonld

show "expectation unmet: the TRO has no @id" \
    report_on instance-tro-without-id.jsonld

exit 0
