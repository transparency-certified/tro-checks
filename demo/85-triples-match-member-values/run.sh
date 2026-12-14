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

title "tro-checks  ·  demo 85: triples-match-member-values (Tier 3 - TRACE-PERMISSIBLE-JSON-LD)"

show "expectation met: 43 member values become 43 triples" \
    report_on instance-triples-match.jsonld

show "expectation unmet: rdfs:comment is written twice, under two names for the same property, so 45 member values become 44 triples" \
    report_on instance-comment-twice.jsonld

show "expectation not assessed: an attribute is defined twice, which node-defined-once reports" \
    report_on instance-attribute-twice.jsonld

exit 0
