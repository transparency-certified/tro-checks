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

title "tro-checks  ·  demo 90: operating procedures (Tier 6 - STANDALONE-TRO)"

show "expectation met: the TRS declares two operating procedures, and the TRP references one and gives its command" \
    report_on instance-procedures.jsonld

show "expectation unmet: the TRP's trov:procedure references a procedure the TRS does not declare" \
    report_on instance-procedure-undeclared.jsonld

show "expectation unmet: the TRP's trov:command is an array, not one string" \
    report_on instance-command-array.jsonld

show "expectation unmet: the TRS's trov:hasOperatingProcedure is one object, not an array" \
    report_on instance-procedures-not-array.jsonld

show "expectation unmet: an operating procedure has no @type" \
    report_on instance-procedure-untyped.jsonld

show "expectation unmet: a TRP, not the TRS, has a trov:hasOperatingProcedure" \
    report_on instance-procedures-on-trp.jsonld

show "expectation unmet: the TRO, not a TRP, has a trov:procedure" \
    report_on instance-procedure-on-tro.jsonld

show "expectation unmet: an artifact, not a TRP, has a trov:command" \
    report_on instance-command-on-artifact.jsonld

show "expectation unmet: the TRP's trov:procedure is a string, not a reference" \
    report_on instance-procedure-string.jsonld

show "expectation unmet: the TRP's trov:command is a number, not a string" \
    report_on instance-command-number.jsonld

show "expectation unmet: one value of the TRS's trov:hasOperatingProcedure is a string, not a trov:OperatingProcedure" \
    report_on instance-procedure-entry-string.jsonld

exit 0
