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

report_on_rc1() {
    check-tro --target-tier TROV-TERMS-AND-VALUES-VALID --target-version trace-0.2-rc1 --compact --candidate "$1" --report "tmp/${1%.jsonld}__trace-0.2-rc1.md"
    echo
    cat "tmp/${1%.jsonld}__trace-0.2-rc1.md"
}

title "tro-checks  ·  demo 78: trov-version-matches-prefix (Tier 4 - TROV-TERMS-AND-VALUES-VALID)"

show "expectation met: the TRO declares version 0.2 and the trov prefix maps to the 0.2 namespace" \
    report_on instance-version-0.2.jsonld

show "not assessed: version 0.1 is not a known version of TROV under trace-main, so trov-version-known fails first" \
    report_on instance-version-0.1.jsonld

show "expectation met at version trace-0.2-rc1, the release candidate forked from trace-main: the same TRO" \
    report_on_rc1 instance-version-0.2.jsonld

exit 0
