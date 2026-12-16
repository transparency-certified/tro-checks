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

title "tro-checks  ·  demo 43: trov-tro-attributes-predefined (Tier 4 - USES-TROV-CORRECTLY)"

show "expectation met: the TRO attribute is trov:IncludesAllInputData" \
    report_on instance-predefined.jsonld

show "expectation unmet: a TRO attribute is typed trov:InternetIsolation, a performance attribute" \
    report_on instance-performance-attribute-as-tro-attribute.jsonld

show "expectation unmet at version trace-main: trov:IncludesAllInputData is named trov:IdentifiesAllInputData there" \
    report_on instance-predefined__trace-main.jsonld trace-main

show "expectation met at version trace-main: the TRO attribute is trov:IdentifiesAllInputData" \
    report_on instance-identifies-all-input-data.jsonld trace-main

show "expectation unmet at version trace-2026-04-19: that version predefines none of these six TRO attributes" \
    report_on instance-attributes-matching-capabilities.jsonld trace-2026-04-19

show "expectation met at version trace-main: all six TRO attributes are predefined" \
    report_on instance-attributes-matching-capabilities__trace-main.jsonld trace-main

exit 0
