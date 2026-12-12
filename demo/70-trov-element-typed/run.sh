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

title "tro-checks  ·  demo 70: trov-element-typed (Tier 6 - STANDALONE-TRO)"

show "expectation met: every TROV element has an @type that references its TROV class" \
    report_on instance-elements-typed.jsonld

show "expectation unmet: an artifact location has no @type" \
    report_on instance-artifact-location-untyped.jsonld

show "expectation unmet: an arrangement binding's @type references trov:ArtifactArrangement" \
    report_on instance-binding-mistyped.jsonld

exit 0
