#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    check-tro --target-tier LINKABLE-TRO --compact --candidate "$1" --report "tmp/$(basename "${1%.jsonld}").md"
    echo
    grep -E '^(This candidate is expected|Expectation unmet in)' "tmp/$(basename "${1%.jsonld}").md"
}

title "tro-checks  ·  demo 93: a large TRO (Tier 7 - LINKABLE-TRO)"

show "a TRO of 4000 artifacts, each with a hash that has no @id, written by make-large-tro.js" \
    node make-large-tro.js 4000 tmp/instance-large.jsonld

show "expectation unmet: node-ids-present, in 4000 places, reported in full" \
    report_on tmp/instance-large.jsonld

exit 0
