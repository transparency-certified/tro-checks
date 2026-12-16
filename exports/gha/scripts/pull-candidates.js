#!/usr/bin/env node
//
// Run at the top of a repository clone, pulls the candidates its pull-list.json names from other
// repositories: finds the commit and manifest entry of each, checks that they can be pulled, and copies
// each into candidates/ under its name here, with a manifest entry saying where it came from.
//
//   pull-candidates resolve          prints the pull list with each line's commit and manifest entry
//   pull-candidates check RESOLVED   stops if the resolved pull list cannot be pulled
//   pull-candidates copy RESOLVED    copies the candidates the resolved pull list names
//   pull-candidates pull             resolves, checks and copies
//
// A source owner/repository is fetched from https://github.com, or from PULL_CANDIDATES_GIT_BASE when set.

// @ts-check

const childProcess = require('node:child_process')
const fs = require('node:fs')
const os = require('node:os')
const path = require('node:path')
const { parseArgs } = require('node:util')

const PULL_LIST_FILE = 'pull-list.json'
const CANDIDATES_DIRECTORY = 'candidates'
const MANIFEST_FILE = path.join(CANDIDATES_DIRECTORY, 'manifest.json')
const GIT_TIMEOUT_MILLISECONDS = 30000
/** The most git may write; only ls-remote's few lines are read, but Node's 1 MB default is never relied on. */
const GIT_OUTPUT_LIMIT = 1024 * 1024 * 1024

/**
 * @typedef {object} PullListLine
 * @property {string} source  the repository the candidate is pulled from, as owner/repository
 * @property {string} candidate  its name there
 * @property {string} [name]  its name here
 * @property {string} [ref]  the branch or tag to pull from
 * @property {*} [target]  its targets here
 */
/**
 * @typedef {object} ResolvedLine
 * @property {string} source
 * @property {string} candidate
 * @property {string} name
 * @property {string} [ref]
 * @property {*} [target]
 * @property {string} commit  the commit the ref points to now, or "" if it was not found
 * @property {Object<string, *>|null} entry  the candidate's manifest entry there, or null if there is none
 */

/**
 * @param {string} file
 * @returns {*}
 */
function readJsonFile(file) {
    return JSON.parse(fs.readFileSync(file, 'utf8'))
}

/**
 * @param {string} file
 * @param {*} value
 */
function writeJsonFile(file, value) {
    fs.writeFileSync(file, JSON.stringify(value, null, 2) + '\n')
}

/** @returns {Object<string, Object<string, *>>} */
function readManifest() {
    if (!fs.existsSync(MANIFEST_FILE)) {
        return {}
    }
    return readJsonFile(MANIFEST_FILE)
}

/**
 * @param {string} source  owner/repository
 * @returns {string}
 */
function urlOf(source) {
    let gitBase = 'https://github.com'
    if (process.env.PULL_CANDIDATES_GIT_BASE) {
        gitBase = process.env.PULL_CANDIDATES_GIT_BASE
    }
    return `${gitBase}/${source}`
}

/**
 * @param {string[]} gitArguments
 * @param {string} [directory]
 * @returns {string|null}  what git printed, or null if git failed
 * @throws {Error} if git could not be run, ran past its time, or wrote past its output limit
 */
function runGit(gitArguments, directory) {
    const result = childProcess.spawnSync('git', gitArguments, {
        cwd: directory,
        encoding: 'utf8',
        timeout: GIT_TIMEOUT_MILLISECONDS,
        maxBuffer: GIT_OUTPUT_LIMIT,
    })
    if (result.error) throw new Error(`git ${gitArguments[0]}: ${result.error.message}`)
    if (result.status !== 0) {
        return null
    }
    return result.stdout
}

/**
 * @param {string} source
 * @param {string} ref  a branch or tag, or HEAD for the default branch
 * @returns {string}  the commit the ref points to now, or "" if it was not found
 */
function findCommit(source, ref) {
    const listing = runGit(['ls-remote', urlOf(source), ref, `${ref}^{}`])
    if (listing === null) {
        return ''
    }
    const listedRefs = listing.split('\n').filter((line) => line !== '')

    // An annotated tag is listed twice: as the tag, and, ending ^{}, as the commit it tags.
    for (const listedRef of listedRefs) {
        if (listedRef.endsWith('^{}')) {
            return listedRef.split('\t')[0]
        }
    }
    if (listedRefs.length > 0) {
        return listedRefs[0].split('\t')[0]
    }
    return ''
}

/**
 * @param {string} source
 * @param {string} commit
 * @returns {string|null}  a new directory holding the source's candidates/ at the commit, or null if it could not be fetched
 */
function fetchCandidatesOf(source, commit) {
    const sourceDirectory = fs.mkdtempSync(path.join(os.tmpdir(), 'pulled-source-'))
    const fetched = runGit(['init', '-q'], sourceDirectory) !== null
        && runGit(['fetch', '-q', '--depth', '1', urlOf(source), commit], sourceDirectory) !== null
        && runGit(['checkout', '-q', 'FETCH_HEAD', '--', CANDIDATES_DIRECTORY], sourceDirectory) !== null
    if (!fetched) {
        fs.rmSync(sourceDirectory, { recursive: true, force: true })
        return null
    }
    return sourceDirectory
}

/**
 * @param {PullListLine} line
 * @returns {ResolvedLine}
 */
function resolveLine(line) {
    let ref = 'HEAD'
    if (line.ref !== undefined) {
        ref = line.ref
    }
    let name = line.candidate
    if (line.name !== undefined) {
        name = line.name
    }

    const commit = findCommit(line.source, ref)

    /** @type {Object<string, *>|null} */ let entry = null
    if (commit !== '') {
        const sourceDirectory = fetchCandidatesOf(line.source, commit)
        if (sourceDirectory !== null) {
            const sourceManifestFile = path.join(sourceDirectory, MANIFEST_FILE)
            if (fs.existsSync(sourceManifestFile)) {
                const sourceManifest = readJsonFile(sourceManifestFile)
                if (sourceManifest[line.candidate] !== undefined) {
                    entry = sourceManifest[line.candidate]
                }
            }
            fs.rmSync(sourceDirectory, { recursive: true, force: true })
        }
    }

    return Object.assign({}, line, { name: name, commit: commit, entry: entry })
}

/**
 * @param {ResolvedLine[]} resolvedPullList
 * @param {Object<string, Object<string, *>>} manifest
 * @returns {string[]}  each reason the pull list cannot be pulled
 */
function findProblems(resolvedPullList, manifest) {
    /** @type {string[]} */ const problems = []

    for (const line of resolvedPullList) {
        if (line.commit === '') {
            let ref = 'the default branch'
            if (line.ref !== undefined) {
                ref = line.ref
            }
            problems.push(`Could not find ${ref} of ${line.source}.`)
        } else if (line.entry === null) {
            problems.push(`${line.source} has no candidate ${line.candidate}.`)
        }
    }

    /** @type {string[]} */ const namesSeen = []
    /** @type {string[]} */ const namesRepeated = []
    for (const line of resolvedPullList) {
        if (namesSeen.includes(line.name) && !namesRepeated.includes(line.name)) {
            namesRepeated.push(line.name)
        }
        namesSeen.push(line.name)
    }
    for (const name of namesRepeated) {
        problems.push(`More than one candidate would be named ${name}.`)
    }

    for (const name of namesSeen) {
        const entryHere = manifest[name]
        if (entryHere !== undefined && entryHere['pulled-from'] === undefined) {
            problems.push(`A candidate made here is already named ${name}.`)
        }
    }

    return problems
}

/**
 * @param {string} name
 * @param {string} directory  a candidates/ directory
 * @returns {string[]}  the candidate's files there: its declaration and any files beside it, such as a signature
 */
function findFilesOfCandidate(name, directory) {
    return fs.readdirSync(directory).filter((file) => file.startsWith(`${name}.`))
}

/**
 * @param {ResolvedLine[]} resolvedPullList
 * @returns {string[]}  what was done, one line each
 */
function copyPulledCandidates(resolvedPullList) {
    const manifest = readManifest()
    /** @type {string[]} */ const actions = []

    const namesToPull = resolvedPullList.map((line) => line.name)
    for (const name of Object.keys(manifest)) {
        const pulledBefore = manifest[name]['pulled-from'] !== undefined
        if (pulledBefore && !namesToPull.includes(name)) {
            for (const file of findFilesOfCandidate(name, CANDIDATES_DIRECTORY)) {
                fs.rmSync(path.join(CANDIDATES_DIRECTORY, file))
            }
            delete manifest[name]
            actions.push(`Removed ${name}, which the pull list no longer names`)
        }
    }

    for (const line of resolvedPullList) {
        const sourceDirectory = fetchCandidatesOf(line.source, line.commit)
        if (sourceDirectory === null) {
            throw new Error(`could not fetch ${line.source} at ${line.commit}`)
        }

        for (const file of findFilesOfCandidate(line.name, CANDIDATES_DIRECTORY)) {
            fs.rmSync(path.join(CANDIDATES_DIRECTORY, file))
        }
        const sourceCandidatesDirectory = path.join(sourceDirectory, CANDIDATES_DIRECTORY)
        for (const file of findFilesOfCandidate(line.candidate, sourceCandidatesDirectory)) {
            const fileEnding = file.slice(line.candidate.length)
            fs.copyFileSync(path.join(sourceCandidatesDirectory, file), path.join(CANDIDATES_DIRECTORY, line.name + fileEnding))
        }
        fs.rmSync(sourceDirectory, { recursive: true, force: true })

        let target = /** @type {Object<string, *>} */ (line.entry).target
        if (line.target !== undefined) {
            target = line.target
        }
        manifest[line.name] = Object.assign({}, line.entry, {
            target: target,
            'pulled-from': `${line.source} at ${line.commit}`,
        })
        actions.push(`Pulled ${line.name}: ${line.candidate} of ${line.source} at ${line.commit.slice(0, 7)}`)
    }

    fs.mkdirSync(CANDIDATES_DIRECTORY, { recursive: true })
    writeJsonFile(MANIFEST_FILE, manifest)
    return actions
}

/**
 * @throws {Error} if the current directory is not the top of a repository clone.
 */
function checkAtTopOfClone() {
    if (!fs.existsSync('.git')) {
        throw new Error('the current directory is not the top of a repository clone (it has no .git)')
    }
}

/** @returns {ResolvedLine[]} */
function resolvePullList() {
    if (!fs.existsSync(PULL_LIST_FILE)) {
        return []
    }
    /** @type {PullListLine[]} */ const pullList = readJsonFile(PULL_LIST_FILE)
    return pullList.map(resolveLine)
}

/**
 * @param {ResolvedLine[]} resolvedPullList
 * @throws {Error} listing every reason the pull list cannot be pulled.
 */
function checkPullList(resolvedPullList) {
    if (!fs.existsSync(PULL_LIST_FILE)) {
        throw new Error(`there is no ${PULL_LIST_FILE}`)
    }
    const problems = findProblems(resolvedPullList, readManifest())
    if (problems.length > 0) {
        throw new Error(`the pull list cannot be pulled:\n- ${problems.join('\n- ')}`)
    }
}

function runResolveCommand() {
    checkAtTopOfClone()
    process.stdout.write(JSON.stringify(resolvePullList(), null, 2) + '\n')
}

/** @param {string} resolvedFile */
function runCheckCommand(resolvedFile) {
    checkAtTopOfClone()
    checkPullList(readJsonFile(resolvedFile))
}

/** @param {string} resolvedFile */
function runCopyCommand(resolvedFile) {
    checkAtTopOfClone()
    for (const action of copyPulledCandidates(readJsonFile(resolvedFile))) {
        process.stdout.write(`${action}\n`)
    }
}

function runPullCommand() {
    checkAtTopOfClone()
    const resolvedPullList = resolvePullList()
    checkPullList(resolvedPullList)
    for (const action of copyPulledCandidates(resolvedPullList)) {
        process.stdout.write(`${action}\n`)
    }
}

const EXIT = {
    DONE: 0,
    COULD_NOT_PULL: 2,
}

/** @returns {number}  the exit status */
function runAsCommand() {
    try {
        const commandLineWords = parseArgs({
            args: process.argv.slice(2),
            options: {},
            allowPositionals: true,
        }).positionals

        const command = commandLineWords[0]
        const resolvedFile = commandLineWords[1]

        if (command === 'resolve') {
            runResolveCommand()
        } else if (command === 'check') {
            if (resolvedFile === undefined) {
                throw new Error('check needs the file the resolve command wrote')
            }
            runCheckCommand(resolvedFile)
        } else if (command === 'copy') {
            if (resolvedFile === undefined) {
                throw new Error('copy needs the file the resolve command wrote')
            }
            runCopyCommand(resolvedFile)
        } else if (command === 'pull') {
            runPullCommand()
        } else if (command === undefined) {
            throw new Error('no command given; the commands are resolve, check, copy and pull')
        } else {
            throw new Error(`no command ${command}; the commands are resolve, check, copy and pull`)
        }

        return EXIT.DONE
    } catch (error) {
        process.stderr.write(`pull-candidates: ${error instanceof Error ? error.message : String(error)}\n`)
        return EXIT.COULD_NOT_PULL
    }
}

process.exitCode = runAsCommand()
