// Run pull-candidates in a dummy clone, pulling from dummy source repositories, and check what arrives.

// @ts-check

const assert = require('node:assert/strict')
const childProcess = require('node:child_process')
const fs = require('node:fs')
const os = require('node:os')
const path = require('node:path')

const PULL_CANDIDATES_PROGRAM = path.join(__dirname, '..', 'exports', 'gha', 'scripts', 'pull-candidates.js')

/**
 * @typedef {object} ProgramRun
 * @property {number|null} exitStatus
 * @property {string} output
 * @property {string} errors
 */

/**
 * @param {string[]} gitArguments
 * @param {string} directory
 * @returns {string}  what git printed
 */
function runGit(gitArguments, directory) {
    const identity = ['-c', 'user.name=Test', '-c', 'user.email=test@example.org']
    return childProcess.execFileSync('git', identity.concat(gitArguments), { cwd: directory, encoding: 'utf8' })
}

/**
 * Makes a repository holding the given candidate files and manifest, at sourcesDirectory/owner/repository.
 *
 * @param {string} sourcesDirectory
 * @param {string} source  owner/repository
 * @param {Object<string, string>} candidateFiles  file name in candidates/ to content
 * @param {Object<string, *>} manifest
 * @returns {string}  the commit holding them
 */
function makeSource(sourcesDirectory, source, candidateFiles, manifest) {
    const sourceDirectory = path.join(sourcesDirectory, source)
    fs.mkdirSync(path.join(sourceDirectory, 'candidates'), { recursive: true })
    for (const file of Object.keys(candidateFiles)) {
        fs.writeFileSync(path.join(sourceDirectory, 'candidates', file), candidateFiles[file])
    }
    fs.writeFileSync(path.join(sourceDirectory, 'candidates', 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n')

    runGit(['init', '-q', '-b', 'main'], sourceDirectory)
    runGit(['config', 'uploadpack.allowAnySHA1InWant', 'true'], sourceDirectory)
    runGit(['add', '.'], sourceDirectory)
    runGit(['commit', '-q', '-m', 'Add the candidates'], sourceDirectory)
    return runGit(['rev-parse', 'HEAD'], sourceDirectory).trim()
}

/**
 * @param {*} pullList  written as pull-list.json, unless undefined
 * @param {Object<string, *>} manifest  written as candidates/manifest.json
 * @param {Object<string, string>} candidateFiles  file name in candidates/ to content
 * @returns {string}  a new directory standing for the top of a repository clone
 */
function makeDummyClone(pullList, manifest, candidateFiles) {
    const topOfClone = fs.mkdtempSync(path.join(os.tmpdir(), 'dummy-clone-'))
    fs.mkdirSync(path.join(topOfClone, '.git'))
    fs.mkdirSync(path.join(topOfClone, 'candidates'))
    for (const file of Object.keys(candidateFiles)) {
        fs.writeFileSync(path.join(topOfClone, 'candidates', file), candidateFiles[file])
    }
    fs.writeFileSync(path.join(topOfClone, 'candidates', 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n')
    if (pullList !== undefined) {
        fs.writeFileSync(path.join(topOfClone, 'pull-list.json'), JSON.stringify(pullList) + '\n')
    }
    return topOfClone
}

/**
 * @param {string[]} commandLineWords
 * @param {string} currentDirectory
 * @param {string} sourcesDirectory
 * @returns {ProgramRun}
 */
function runPullCandidates(commandLineWords, currentDirectory, sourcesDirectory) {
    const environment = Object.assign({}, process.env, { PULL_CANDIDATES_GIT_BASE: `file://${sourcesDirectory}` })
    const result = childProcess.spawnSync('node', [PULL_CANDIDATES_PROGRAM].concat(commandLineWords), {
        cwd: currentDirectory,
        env: environment,
        encoding: 'utf8',
    })
    return { exitStatus: result.status, output: result.stdout, errors: result.stderr }
}

/**
 * @param {string} topOfClone
 * @returns {*}
 */
function readManifestOf(topOfClone) {
    return JSON.parse(fs.readFileSync(path.join(topOfClone, 'candidates', 'manifest.json'), 'utf8'))
}

/**
 * @param {string} topOfClone
 * @returns {string[]}  the files in candidates/, sorted
 */
function listCandidateFiles(topOfClone) {
    return fs.readdirSync(path.join(topOfClone, 'candidates')).sort()
}

const SOURCE_TARGET = [{ tier: 'STANDALONE-TRO', version: 'trace-main' }]
const SOURCE_CANDIDATE_FILES = {
    '01-unsigned.jsonld': '{"one": 1}\n',
    '01-unsigned-variant.jsonld': '{"variant": 1}\n',
    '02-signed.jsonld': '{"two": 2}\n',
    '02-signed.sig': 'signature\n',
}
const SOURCE_MANIFEST = {
    '01-unsigned': { target: SOURCE_TARGET, description: 'One.' },
    '01-unsigned-variant': { target: SOURCE_TARGET, description: 'Variant.' },
    '02-signed': { target: SOURCE_TARGET, description: 'Two.' },
}
const MADE_HERE_MANIFEST = { 'made-here': { target: SOURCE_TARGET, description: 'Made here.' } }
const MADE_HERE_FILES = { 'made-here.jsonld': '{"here": true}\n' }

describe('pull-candidates pull', function () {

    /** @type {string} */ let sourcesDirectory
    /** @type {string} */ let sourceCommit

    before(function () {
        sourcesDirectory = fs.mkdtempSync(path.join(os.tmpdir(), 'dummy-sources-'))
        sourceCommit = makeSource(sourcesDirectory, 'owner/source', SOURCE_CANDIDATE_FILES, SOURCE_MANIFEST)
    })

    it('copies a candidate under its name here, with its manifest entry and where it came from', function () {
        const pullList = [{ source: 'owner/source', candidate: '01-unsigned', name: 'pulled-01' }]
        const clone = makeDummyClone(pullList, {}, {})
        const run = runPullCandidates(['pull'], clone, sourcesDirectory)

        assert.equal(run.exitStatus, 0, run.errors)
        assert.equal(fs.readFileSync(path.join(clone, 'candidates', 'pulled-01.jsonld'), 'utf8'), '{"one": 1}\n')
        assert.deepEqual(readManifestOf(clone)['pulled-01'], {
            target: SOURCE_TARGET,
            description: 'One.',
            'pulled-from': `owner/source at ${sourceCommit}`,
        })
        assert.match(run.output, /^Pulled pulled-01: 01-unsigned of owner\/source at [0-9a-f]{7}$/m)
    })

    it('keeps the candidate\'s name when the pull list gives none', function () {
        const clone = makeDummyClone([{ source: 'owner/source', candidate: '01-unsigned' }], {}, {})
        runPullCandidates(['pull'], clone, sourcesDirectory)

        assert.deepEqual(listCandidateFiles(clone), ['01-unsigned.jsonld', 'manifest.json'])
    })

    it('copies every file of the candidate, and no other candidate\'s', function () {
        const pullList = [
            { source: 'owner/source', candidate: '02-signed', name: 'pulled-02' },
            { source: 'owner/source', candidate: '01-unsigned', name: 'pulled-01' },
        ]
        const clone = makeDummyClone(pullList, {}, {})
        runPullCandidates(['pull'], clone, sourcesDirectory)

        assert.deepEqual(listCandidateFiles(clone), ['manifest.json', 'pulled-01.jsonld', 'pulled-02.jsonld', 'pulled-02.sig'])
    })

    it('gives the candidate the targets the pull list names, in place of its source\'s', function () {
        const target = [{ tier: 'LINKABLE-TRO', version: 'trace-main' }]
        const clone = makeDummyClone([{ source: 'owner/source', candidate: '01-unsigned', target: target }], {}, {})
        runPullCandidates(['pull'], clone, sourcesDirectory)

        assert.deepEqual(readManifestOf(clone)['01-unsigned'].target, target)
    })

    it('leaves the candidates made here alone', function () {
        const clone = makeDummyClone([{ source: 'owner/source', candidate: '01-unsigned' }], MADE_HERE_MANIFEST, MADE_HERE_FILES)
        runPullCandidates(['pull'], clone, sourcesDirectory)

        assert.equal(fs.readFileSync(path.join(clone, 'candidates', 'made-here.jsonld'), 'utf8'), '{"here": true}\n')
        assert.deepEqual(readManifestOf(clone)['made-here'], MADE_HERE_MANIFEST['made-here'])
    })

    it('removes a candidate pulled before that the pull list no longer names, and only that one', function () {
        const clone = makeDummyClone([{ source: 'owner/source', candidate: '02-signed' }], MADE_HERE_MANIFEST, MADE_HERE_FILES)
        runPullCandidates(['pull'], clone, sourcesDirectory)
        fs.writeFileSync(path.join(clone, 'pull-list.json'), JSON.stringify([{ source: 'owner/source', candidate: '01-unsigned' }]))

        const run = runPullCandidates(['pull'], clone, sourcesDirectory)
        assert.equal(run.exitStatus, 0, run.errors)
        assert.deepEqual(listCandidateFiles(clone), ['01-unsigned.jsonld', 'made-here.jsonld', 'manifest.json'])
        assert.deepEqual(Object.keys(readManifestOf(clone)).sort(), ['01-unsigned', 'made-here'])
        assert.match(run.output, /^Removed 02-signed, which the pull list no longer names$/m)
    })

    it('pulls from the commit an annotated tag names', function () {
        const taggedSources = fs.mkdtempSync(path.join(os.tmpdir(), 'dummy-sources-'))
        const taggedCommit = makeSource(taggedSources, 'owner/tagged', SOURCE_CANDIDATE_FILES, SOURCE_MANIFEST)
        runGit(['tag', '-a', 'v1', '-m', 'Version 1'], path.join(taggedSources, 'owner/tagged'))

        const clone = makeDummyClone([{ source: 'owner/tagged', candidate: '01-unsigned', ref: 'v1' }], {}, {})
        const run = runPullCandidates(['pull'], clone, taggedSources)

        assert.equal(run.exitStatus, 0, run.errors)
        assert.equal(readManifestOf(clone)['01-unsigned']['pulled-from'], `owner/tagged at ${taggedCommit}`)
    })
})

describe('pull-candidates, given a pull list that cannot be pulled', function () {

    /** @type {string} */ let sourcesDirectory

    before(function () {
        sourcesDirectory = fs.mkdtempSync(path.join(os.tmpdir(), 'dummy-sources-'))
        makeSource(sourcesDirectory, 'owner/source', SOURCE_CANDIDATE_FILES, SOURCE_MANIFEST)
    })

    /**
     * @param {*} pullList
     * @param {RegExp} problem
     */
    function assertRefused(pullList, problem) {
        const clone = makeDummyClone(pullList, MADE_HERE_MANIFEST, MADE_HERE_FILES)
        const run = runPullCandidates(['pull'], clone, sourcesDirectory)

        assert.equal(run.exitStatus, 2)
        assert.match(run.errors, problem)
        assert.deepEqual(listCandidateFiles(clone), ['made-here.jsonld', 'manifest.json'])
        assert.deepEqual(readManifestOf(clone), MADE_HERE_MANIFEST)
    }

    it('stops, copying nothing, when a source cannot be found', function () {
        assertRefused([{ source: 'owner/missing', candidate: '01-unsigned' }],
            /- Could not find the default branch of owner\/missing\./)
    })

    it('stops, copying nothing, when a source has no such branch or tag', function () {
        assertRefused([{ source: 'owner/source', candidate: '01-unsigned', ref: 'no-such-branch' }],
            /- Could not find no-such-branch of owner\/source\./)
    })

    it('stops, copying nothing, when a source has no such candidate', function () {
        assertRefused([{ source: 'owner/source', candidate: '03-missing' }],
            /- owner\/source has no candidate 03-missing\./)
    })

    it('stops, copying nothing, when two candidates would have the same name', function () {
        assertRefused([
            { source: 'owner/source', candidate: '01-unsigned', name: 'same' },
            { source: 'owner/source', candidate: '02-signed', name: 'same' },
        ], /- More than one candidate would be named same\./)
    })

    it('stops, copying nothing, when a candidate made here already has the name', function () {
        assertRefused([{ source: 'owner/source', candidate: '01-unsigned', name: 'made-here' }],
            /- A candidate made here is already named made-here\./)
    })

    it('names every problem at once', function () {
        assertRefused([
            { source: 'owner/missing', candidate: '01-unsigned' },
            { source: 'owner/source', candidate: '03-missing' },
        ], /- Could not find the default branch of owner\/missing\.\n- owner\/source has no candidate 03-missing\./)
    })

    it('stops when there is no pull list', function () {
        const clone = makeDummyClone(undefined, {}, {})
        const run = runPullCandidates(['pull'], clone, sourcesDirectory)

        assert.equal(run.exitStatus, 2)
        assert.match(run.errors, /there is no pull-list\.json/)
    })
})

describe('pull-candidates resolve, check and copy, as the workflow runs them', function () {

    it('reaches the same candidates as pull', function () {
        const sourcesDirectory = fs.mkdtempSync(path.join(os.tmpdir(), 'dummy-sources-'))
        const sourceCommit = makeSource(sourcesDirectory, 'owner/source', SOURCE_CANDIDATE_FILES, SOURCE_MANIFEST)
        const clone = makeDummyClone([{ source: 'owner/source', candidate: '02-signed' }], {}, {})

        const resolveRun = runPullCandidates(['resolve'], clone, sourcesDirectory)
        assert.equal(resolveRun.exitStatus, 0, resolveRun.errors)
        const resolvedPullList = JSON.parse(resolveRun.output)
        assert.deepEqual(resolvedPullList, [{
            source: 'owner/source',
            candidate: '02-signed',
            name: '02-signed',
            commit: sourceCommit,
            entry: SOURCE_MANIFEST['02-signed'],
        }])

        const resolvedFile = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'resolved-')), 'resolved.json')
        fs.writeFileSync(resolvedFile, resolveRun.output)
        assert.equal(runPullCandidates(['check', resolvedFile], clone, sourcesDirectory).exitStatus, 0)
        assert.equal(runPullCandidates(['copy', resolvedFile], clone, sourcesDirectory).exitStatus, 0)

        assert.deepEqual(listCandidateFiles(clone), ['02-signed.jsonld', '02-signed.sig', 'manifest.json'])
    })

    it('resolves to an empty list when there is no pull list, which check then refuses', function () {
        const clone = makeDummyClone(undefined, {}, {})
        const resolveRun = runPullCandidates(['resolve'], clone, os.tmpdir())
        assert.deepEqual(JSON.parse(resolveRun.output), [])

        const resolvedFile = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'resolved-')), 'resolved.json')
        fs.writeFileSync(resolvedFile, resolveRun.output)
        const checkRun = runPullCandidates(['check', resolvedFile], clone, os.tmpdir())
        assert.equal(checkRun.exitStatus, 2)
        assert.match(checkRun.errors, /there is no pull-list\.json/)
    })
})

describe('pull-candidates, run anywhere but the top of a clone, or given no command it knows', function () {

    it('stops outside a clone', function () {
        const run = runPullCandidates(['pull'], fs.mkdtempSync(path.join(os.tmpdir(), 'not-a-clone-')), os.tmpdir())
        assert.equal(run.exitStatus, 2)
        assert.match(run.errors, /the current directory is not the top of a repository clone/)
    })

    it('stops when no command is given', function () {
        const run = runPullCandidates([], makeDummyClone([], {}, {}), os.tmpdir())
        assert.equal(run.exitStatus, 2)
        assert.match(run.errors, /no command given; the commands are resolve, check, copy and pull/)
    })

    it('stops when check is given no resolved pull list', function () {
        const run = runPullCandidates(['check'], makeDummyClone([], {}, {}), os.tmpdir())
        assert.equal(run.exitStatus, 2)
        assert.match(run.errors, /check needs the file the resolve command wrote/)
    })
})
