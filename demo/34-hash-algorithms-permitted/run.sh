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

title "tro-checks  ·  demo 34: hash-algorithms-permitted (Tier 4 - USES-TROV-CORRECTLY)"

show "expectation met: the hashes name sha256, sha512 and sha3-256" \
    report_on instance-permitted-algorithms.jsonld

show "expectation unmet: an artifact carries an md5 hash, which TRACE does not permit, beside its sha256" \
    report_on instance-md5-beside-sha256.jsonld

show "expectation unmet: the algorithm is spelled SHA-256, which is not the permitted spelling" \
    report_on instance-algorithm-misspelled.jsonld

show "expectation unmet: a hash names no algorithm" \
    report_on instance-hash-without-algorithm.jsonld

show "expectation unmet at version trace-2026-04-19: hmac-sha256 is not an algorithm that version permits" \
    report_on instance-keyed-hash.jsonld trace-2026-04-19

show "expectation met at version trace-main: hmac-sha256 is permitted" \
    report_on instance-keyed-hash__trace-main.jsonld trace-main

exit 0
