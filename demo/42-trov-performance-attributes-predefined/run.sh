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

title "tro-checks  ·  demo 42: trov-performance-attributes-predefined (Tier 4 - USES-TROV-CORRECTLY)"

show "expectation met: one performance attribute is TROV's trov:InternetIsolation, the other the producer's ex:AuditLogged" \
    report_on instance-predefined-and-custom.jsonld

show "expectation unmet: a performance attribute is typed trov:CanProvideInternetIsolation, a capability" \
    report_on instance-capability-as-attribute.jsonld

show "expectation unmet at version trace-2026-04-19: that version predefines only two of these seven performance attributes" \
    report_on instance-attributes-matching-capabilities.jsonld trace-2026-04-19

show "expectation met at version trace-main: all seven performance attributes are predefined" \
    report_on instance-attributes-matching-capabilities__trace-main.jsonld trace-main

show "expectation unmet at version trace-main: trov:OutputsExcluded is an attribute of a TRO, not of a performance" \
    report_on instance-tro-attribute-as-performance-attribute.jsonld trace-main

exit 0
