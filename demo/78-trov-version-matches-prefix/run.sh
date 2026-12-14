#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier TROV-TERMS-AND-VALUES-VALID --target-version trace-main --compact --candidate "$1" --report "tmp/${1%.jsonld}.md"
    echo
    cat "tmp/${1%.jsonld}.md"
}

title "tro-checks  ·  demo 78: trov-version-matches-prefix (Tier 4 - TROV-TERMS-AND-VALUES-VALID)"

show "expectation met: the TRO declares version 0.1 and the trov prefix maps to the 0.1 namespace" \
    report_on instance-version-0.1.jsonld

show "not assessed: version 0.2 is not a known version of TROV, so trov-version-known fails first" \
    report_on instance-version-0.2.jsonld

exit 0
