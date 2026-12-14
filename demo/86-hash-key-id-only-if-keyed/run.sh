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

title "tro-checks  ·  demo 86: hash-key-id-only-if-keyed (Tier 4 - TROV-TERMS-AND-VALUES-VALID)"

show "expectation met: the artifact has a sha256 hash, and an hmac-sha256 hash with its key id" \
    report_on instance-keyed-hash.jsonld

show "expectation unmet: a sha256 hash has a key id, though sha256 uses no key" \
    report_on instance-key-id-on-sha256.jsonld

exit 0
