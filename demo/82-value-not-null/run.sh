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

title "tro-checks  ·  demo 82: value-not-null (Tier 3 - TRACE-PERMISSIBLE-JSON-LD)"

show "expectation met: no member value is null" \
    report_on instance-no-null.jsonld

show "expectation unmet: schema:name is null, which a processor drops" \
    report_on instance-null-name.jsonld

exit 0
