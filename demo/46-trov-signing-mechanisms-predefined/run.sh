#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier USES-TROV-CORRECTLY --compact --candidate "$1" --report "tmp/${1%.jsonld}.md"
    echo
    cat "tmp/${1%.jsonld}.md"
}

report_on_main() {
    cat "$1"
    echo
    check-tro --target-tier TROV-TERMS-AND-VALUES-VALID --target-version trace-main --compact --candidate "$1" --report "tmp/${1%.jsonld}__trace-main.md"
    echo
    cat "tmp/${1%.jsonld}__trace-main.md"
}

title "tro-checks  ·  demo 46: trov-signing-mechanisms-predefined (Tier 4 - USES-TROV-CORRECTLY)"

show "expectation met: the TRO is signed with trov:X509CMSSigning" \
    report_on instance-predefined-mechanism.jsonld

show "expectation met: the TRO is signed with the producer's ex:ThresholdSigning" \
    report_on instance-custom-mechanism.jsonld

show "expectation unmet at version trace-main: ex:ThresholdSigning is not one of the mechanisms TROV predefines" \
    report_on_main instance-custom-mechanism-main.jsonld

show "expectation met at version trace-main: the TRO is signed with trov:X509CMSSigning" \
    report_on_main instance-predefined-mechanism-main.jsonld

show "expectation unmet: the signing mechanism is trov:CanProvideInternetIsolation, a capability" \
    report_on instance-capability-as-mechanism.jsonld

show "expectation unmet: the signing mechanism is identified by a string, not by reference" \
    report_on instance-mechanism-as-string.jsonld

exit 0
