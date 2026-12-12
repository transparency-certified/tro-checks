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

title "tro-checks  ·  demo 71: artifact-location-has-path-and-artifact (Tier 6 - STANDALONE-TRO)"

show "expectation met: the artifact location has a trov:path and a trov:artifact" \
    report_on instance-path-and-artifact.jsonld

show "expectation unmet: the artifact location has no trov:path" \
    report_on instance-no-path.jsonld

exit 0
