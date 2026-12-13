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

title "tro-checks  ·  demo 73: binding-references-arrangement (Tier 6 - STANDALONE-TRO)"

show "expectation met: the arrangement binding has a trov:arrangement that references its arrangement" \
    report_on instance-binding-named.jsonld

show "expectation unmet: the arrangement binding has no trov:arrangement" \
    report_on instance-binding-unnamed.jsonld

exit 0
