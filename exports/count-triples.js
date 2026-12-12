#!/usr/bin/env node
//
// Have a JSON-LD processor read a document, and write as JSON the statements its member values make,
// the distinct triples the processor gives it, and every warning the processor raises on the way.
//
//   count-triples <document>

// @ts-check

const fs = require('node:fs')
// @ts-ignore: jsonld ships no type declarations
const jsonld = require('jsonld')

/**
 * @param {Object<string, *>} node  a node object
 * @returns {number}  the statements its member values make: one per type, and one per value of every other
 *   member but @id and @context, counting each value of an array and the statements of every node it holds
 */
function statementsOf(node) {
    let statements = 0
    for (const [name, value] of Object.entries(node)) {
        if (name === '@id' || name === '@context') continue
        const values = Array.isArray(value) ? value : [value]
        if (name === '@type') {
            statements += values.length
            continue
        }
        for (const each of values) {
            statements += 1
            if (each !== null && typeof each === 'object' && !Array.isArray(each)) statements += statementsOf(each)
        }
    }
    return statements
}

/** Refuses to load any document from outside the candidate. */
async function refuseToLoad(/** @type {string} */ url) {
    throw new Error(`refused to load ${url}`)
}

async function main() {
    const document = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'))
    const graph = document['@graph'] ?? []
    const statements = (Array.isArray(graph) ? graph : [graph])
        .reduce((sum, node) => sum + (node !== null && typeof node === 'object' ? statementsOf(node) : 0), 0)
    /** @type {{ code: string, message: string, details: * }[]} */ const events = []
    const options = {
        documentLoader: refuseToLoad,
        // Relative @ids resolve against the document's own address where it declares no @base; this one stands in.
        base: 'https://candidate.invalid/',
        eventHandler: (/** @type {*} */ { event }) => { events.push({ code: event.code, message: event.message, details: event.details }) },
    }
    const quads = await jsonld.toRDF(document, options)
    /** @param {*} term */
    const key = (term) => [term.termType, term.value, term.datatype?.value ?? '', term.language ?? '']
    const distinct = new Set(quads.map((/** @type {*} */ quad) =>
        JSON.stringify([key(quad.subject), key(quad.predicate), key(quad.object), key(quad.graph)])))
    process.stdout.write(`${JSON.stringify({ statements, triples: distinct.size, events })}\n`)
}

main()
