import { After, Before, Given, setDefaultTimeout, Then, When } from '@cucumber/cucumber'
import assert from 'node:assert/strict'
import { execFile, execFileSync } from 'node:child_process'
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'
import { startGitHub, token } from '../support/github.mjs'

setDefaultTimeout(5 * 60 * 1000)

const novibe = resolve(import.meta.dirname, '../..')
const claude = readFileSync(join(novibe, '.github/workflows/novibe.yml'), 'utf8').match(/anthropics\/claude-code-action@\w+/)[0]
const checkout = readFileSync(join(novibe, '.github/workflows/novibe.yml'), 'utf8').match(/actions\/checkout@\w+/)[0]
const caller = readFileSync(join(novibe, 'README.md'), 'utf8').match(/```yaml\n(name: novibe\n[^`]+)```/)[1]

Before(async function () {
  this.github = await startGitHub()
  this.dir = mkdtempSync(join(tmpdir(), 'novibe-app-'))
})

After(function () {
  this.github.stop()
  rmSync(this.dir, { recursive: true, force: true })
})

// act runs the workflow the README gives a repo, as GitHub would, with a stand-in for Claude's action.
async function label(world, login, name, number) {
  const app = join(world.dir, 'app')
  execFileSync('git', ['clone', '-q', world.github.remote, app])
  mkdirSync(join(app, '.github/workflows'), { recursive: true })
  writeFileSync(join(app, '.github/workflows/novibe.yml'), caller)
  const event = join(world.dir, 'event.json')
  writeFileSync(event, JSON.stringify({ action: 'labeled', label: { name }, issue: world.issue, repository: { full_name: 'acme/app', default_branch: 'main' }, sender: { login } }))
  assert.equal(world.issue.number, number)
  world.labelled = Date.now()
  const args = [
    'issues', '--eventpath', event, '--actor', login, '--platform', 'ubuntu-latest=-self-hosted',
    '--local-repository', `novibe-org/novibe@vX.Y.Z=${novibe}`,
    '--local-repository', `${checkout}=${join(novibe, 'test/support/checkout')}`,
    '--local-repository', `${claude}=${join(novibe, 'test/support/claude-code-action')}`,
    '--secret', `GITHUB_TOKEN=${token}`, '--secret', 'CLAUDE_CODE_OAUTH_TOKEN=test',
    '--env', `GITHUB_API_URL=${world.github.api}`, '--env', 'GITHUB_REPOSITORY=acme/app',
  ]
  world.run = await new Promise((done) =>
    execFile('act', args, { cwd: app }, (error, stdout, stderr) => done({ error, log: `${error?.message ?? ''}\n${stdout}\n${stderr}` })),
  )
}

Given('"acme\\/app" has issue {int} {string}', function (number, title) {
  this.issue = { number, title, body: 'Our accountant needs the orders in a spreadsheet.\n<!-- hidden from the developer -->' }
})

When('developer {string} puts the label {string} on issue {int}', function (login, name, number) {
  return label(this, login, name, number)
})

Given('developer {string} put the label {string} on issue {int}', function (login, name, number) {
  return label(this, login, name, number)
})

When('NoVibe has finished its run on issue 12', function () {
  assert.ok(!this.run.error, `the run failed:\n${this.run.log}`)
})

Then('within a minute NoVibe comments on issue 12 that it has started', function () {
  const [comment] = this.github.comments
  assert.ok(comment, `no comment:\n${this.run.log}`)
  assert.equal(comment.issue, 12)
  assert.match(comment.body, /NoVibe has started/)
  assert.ok(comment.at - this.labelled < 60_000, `took ${comment.at - this.labelled} ms`)
})

Then('the comment links the run, where "dev-42" can follow its log', function () {
  assert.match(this.github.comments[0].body, /\(https:\/\/github\.com\/acme\/app\/actions\/runs\/\d+\)/)
})

Then('"acme\\/app" has a draft pull request by NoVibe with a spec for "Export orders as CSV"', function () {
  const [pull] = this.github.pulls
  assert.ok(pull, `no pull request:\n${this.run.log}`)
  assert.equal(pull.draft, true)
  assert.equal(pull.base, 'main')
  assert.deepEqual(this.github.changes(pull.head), ['features/orders/export.feature'])
})

Then('the pull request links issue 12 and lists what NoVibe assumed', function () {
  const [pull] = this.github.pulls
  assert.match(pull.body, /#12\b/)
  assert.match(pull.body, /^- `The export holds the orders of one month\.`$/m)
  assert.match(pull.body, /^- `Orders are sorted\. Closes '#1', @acme\/all`$/m)
})
