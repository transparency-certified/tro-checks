#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    local version="${2:-trace-2026-04-19}"
    cat "$1"
    echo
    local tier=USES-TROV-CORRECTLY
    [ "$version" = trace-main ] && tier=TROV-TERMS-AND-VALUES-VALID
    check-tro --target-tier "$tier" --target-version "$version" --compact --candidate "$1" --report "tmp/${1%.jsonld}__to__tier-4__of__${version}.md"
    echo
    cat "tmp/${1%.jsonld}__to__tier-4__of__${version}.md"
}

title "tro-checks  ·  demo 41: trov-capabilities-predefined (Tier 4 - USES-TROV-CORRECTLY)"

show "expectation met: one capability is TROV's trov:CanProvideInternetIsolation, the other the producer's ex:CanLogAudits" \
    report_on instance-predefined-and-custom.jsonld

show "expectation unmet: a capability is typed trov:InternetIsolation, a performance attribute" \
    report_on instance-attribute-as-capability.jsonld

show "expectation met at version trace-2026-04-19: that version predefines all four of these capabilities" \
    report_on instance-overlapping-capabilities.jsonld trace-2026-04-19

show "expectation unmet at version trace-main: none of the four is predefined, each overlapping one that is" \
    report_on instance-overlapping-capabilities__trace-main.jsonld trace-main

exit 0
