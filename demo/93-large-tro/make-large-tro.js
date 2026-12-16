// Writes a TRO declaration with as many artifacts as asked for, each with a sha256 hash that has no @id.
// Usage: node make-large-tro.js <artifacts> <out.jsonld>

const fs = require('fs')
const crypto = require('crypto')

const [count, out] = [Number(process.argv[2]), process.argv[3]]
const sha256 = (text) => crypto.createHash('sha256').update(text).digest('hex')

const artifacts = Array.from({ length: count }, (_, index) => ({
    '@id': `composition/1/artifact/${index}`,
    '@type': 'trov:ResearchArtifact',
    'trov:hash': { 'trov:hashAlgorithm': 'sha256', 'trov:hashValue': sha256(`artifact ${index}`) },
}))

const tro = {
    '@context': {
        trov: 'https://w3id.org/trace/trov/0.1#',
        '@base': 'https://transparency-certified.github.io/tro/4a8d2c10-6f3b-4e59-9c21-7b0e5d3a1f84/',
    },
    '@graph': [
        {
            '@id': 'tro',
            '@type': 'trov:TransparentResearchObject',
            'trov:vocabularyVersion': '0.1',
            'trov:wasAssembledBy': { '@id': 'https://trs.example.org/demo/', '@type': 'trov:TrustedResearchSystem' },
            'trov:hasComposition': {
                '@id': 'composition/1',
                '@type': 'trov:ArtifactComposition',
                'trov:hasFingerprint': {
                    '@id': 'fingerprint',
                    '@type': 'trov:CompositionFingerprint',
                    'trov:hash': { '@id': 'fingerprint/hash', 'trov:hashAlgorithm': 'sha256', 'trov:hashValue': sha256('fingerprint') },
                },
                'trov:hasArtifact': artifacts,
            },
        },
    ],
}
fs.writeFileSync(out, JSON.stringify(tro, null, 4) + '\n')
console.log(`wrote ${out}: ${count} artifacts, ${fs.statSync(out).size} bytes`)
