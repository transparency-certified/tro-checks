#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier TRACE-PERMISSIBLE-JSON-LD --target-version trace-main --compact --candidate "$1" --report "tmp/${1%.jsonld}.md"
    echo
    cat "tmp/${1%.jsonld}.md"
}

title "tro-checks  ·  demo 84: node-defined-once (Tier 3 - TRACE-PERMISSIBLE-JSON-LD)"

show "expectation met: each node is defined once, and referred to elsewhere by its @id" \
    report_on instance-nodes-defined-once.jsonld

show "expectation unmet: the artifact composition/artifact/0 is defined in the composition and again at the top of the @graph" \
    report_on instance-artifact-twice.jsonld

exit 0
