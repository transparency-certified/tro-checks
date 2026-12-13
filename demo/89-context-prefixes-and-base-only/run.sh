#!/usr/bin/env bash

source "${REPRO_MNT}/demo/cells.sh"

mkdir -p tmp

report_on() {
    cat "$1"
    echo
    check-tro --target-tier TRACE-PERMISSIBLE-JSON-LD --target-version trace-main --compact --candidate "$1" --report "tmp/${1%.jsonld}.md"
    echo
    cat "tmp/${1%.jsonld}.md"
}

title "tro-checks  ·  demo 89: context-prefixes-and-base-only (Tier 3 - TRACE-PERMISSIBLE-JSON-LD)"

show "expectation met: the @context maps a prefix and gives an @base, nothing else" \
    report_on instance-prefixes-and-base.jsonld

show "expectation unmet: the @context gives ex:createdAt the datatype xsd:dateTime" \
    report_on instance-datatype-iri.jsonld

show "expectation unmet: the @context gives ex:kind the keyword @vocab" \
    report_on instance-datatype-keyword.jsonld

exit 0
