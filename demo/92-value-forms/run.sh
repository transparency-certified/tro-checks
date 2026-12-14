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

title "tro-checks  ·  demo 92: value forms (Tier 7 - STANDALONE-TRO)"

show "expectation met: path a string, artifact and warrant references, public key a string" \
    report_on instance-value-forms.jsonld

show "expectation unmet: an artifact location's trov:path is a number" \
    report_on instance-path-number.jsonld

show "expectation unmet: an artifact location's trov:artifact is a string, not a reference" \
    report_on instance-artifact-string.jsonld

show "expectation unmet: a performance attribute's trov:warrantedBy is a string, not a reference" \
    report_on instance-warrant-string.jsonld

show "expectation met: a TRO attribute's trov:warrantedBy is an array of references to performance attributes" \
    report_on instance-tro-warrant-array.jsonld

show "expectation unmet: a TRO attribute's trov:warrantedBy is a string, not a reference" \
    report_on instance-tro-warrant-string.jsonld

show "expectation unmet: the TRS's trov:publicKey is a number, not a string" \
    report_on instance-key-number.jsonld

exit 0
