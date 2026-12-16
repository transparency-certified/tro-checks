#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier DEFINES-TRS --compact --candidate "$1" --report "tmp/${1%.jsonld}.md"
    echo
    cat "tmp/${1%.jsonld}.md"
}

report_on_main() {
    cat "$1"
    echo
    check-tro --target-tier DEFINES-TRS --target-version trace-main --compact --candidate "$1" --report "tmp/${1%.jsonld}__trace-main.md"
    echo
    cat "tmp/${1%.jsonld}__trace-main.md"
}

title "tro-checks  ·  demo 47: trs-defined (Tier 5 - DEFINES-TRS)"

show "expectation met: the TRS is defined in place, as the object of trov:wasAssembledBy" \
    report_on instance-trs-in-place.jsonld

show "expectation met: the TRS is a top-level node, peer to the TRO" \
    report_on instance-trs-top-level.jsonld

show "expectation met: the document is a TRS certificate: the TRS alone, at the top of the @graph" \
    report_on instance-trs-certificate.jsonld

show "expectation unmet: the TRS is defined as the object of trov:wasConductedBy" \
    report_on instance-trs-nested.jsonld

show "expectation unmet: the TRO refers to its TRS and nothing defines it" \
    report_on instance-trs-absent.jsonld

show "expectation unmet at version trace-main: the TRS is defined both in place and at the top of the @graph" \
    report_on_main instance-trs-in-both-places.jsonld

show "expectation unmet at version trace-main: two TRSs are defined at the top of the @graph" \
    report_on_main instance-two-trs-beside.jsonld

show "expectation unmet at version trace-main: the TRS is defined as the object of trov:wasConductedBy" \
    report_on_main instance-trs-nested__trace-main.jsonld

show "expectation unmet at version trace-main: the TRO refers to its TRS and nothing defines it" \
    report_on_main instance-trs-absent__trace-main.jsonld

show "expectation met at version trace-main: the TRS is defined once, at the top of the @graph" \
    report_on_main instance-trs-top-level__trace-main.jsonld

exit 0
