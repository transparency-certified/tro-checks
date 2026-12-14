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

title "tro-checks  ·  demo 35: hash-values-correct-form (Tier 4 - USES-TROV-CORRECTLY)"

show "expectation met: sha256, sha512 and blake2b values, lowercase hexadecimal of 64, 128 and 128 digits" \
    report_on instance-correct-forms.jsonld

show "expectation unmet: a sha256 value is the placeholder aaa1..." \
    report_on instance-placeholder.jsonld

show "expectation unmet: a sha256 value is written in uppercase" \
    report_on instance-uppercase.jsonld

show "expectation unmet: a sha512 value has 64 digits, not 128" \
    report_on instance-sha512-too-short.jsonld

show "expectation met at version trace-main: an hmac-sha256 value is lowercase hexadecimal of 64 digits" \
    report_on instance-hmac-sha256.jsonld trace-main

show "expectation unmet at version trace-main: an hmac-sha256 value has 40 digits, not 64" \
    report_on instance-hmac-sha256-too-short.jsonld trace-main

exit 0
