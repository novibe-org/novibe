import { execFileSync } from 'node:child_process'
import { mkdtempSync, rmSync } from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

export const token = 'ghs_novibeTestRun'

// Stands in for GitHub: the repo acme/app, and the REST API as a workflow run reaches it.
export async function startGitHub() {
  const dir = mkdtempSync(join(tmpdir(), 'novibe-github-'))
  const remote = join(dir, 'app.git')
  const git = (...args) => execFileSync('git', ['-C', remote, ...args], { encoding: 'utf8' }).trim()
  execFileSync('git', ['init', '-q', '--bare', '-b', 'main', remote])
  const tree = git('hash-object', '-w', '-t', 'tree', '/dev/null')
  git('update-ref', 'refs/heads/main', git('-c', 'user.name=acme', '-c', 'user.email=dev@acme.test', 'commit-tree', '-m', 'acme app', tree))

  const comments = []
  const pulls = []
  const server = createServer(async (request, response) => {
    const answer = (status, value) => response.writeHead(status, { 'content-type': 'application/json' }).end(JSON.stringify(value))
    const body = JSON.parse(Buffer.concat(await request.toArray()).toString() || '{}')
    if (request.headers.authorization !== `Bearer ${token}`) return answer(401, { message: 'Bad credentials' })
    const issue = request.url.match(/^\/repos\/acme\/app\/issues\/(\d+)\/comments$/)?.[1]
    if (request.method === 'POST' && issue) return answer(201, comments[comments.push({ ...body, issue: Number(issue), at: Date.now() }) - 1])
    if (request.method === 'POST' && request.url === '/repos/acme/app/pulls') return answer(201, pulls[pulls.push(body) - 1])
    answer(404, { message: 'Not Found' })
  })
  await new Promise((listening) => server.listen(0, '127.0.0.1', listening))

  return {
    api: `http://127.0.0.1:${server.address().port}`,
    remote,
    comments,
    pulls,
    changes: (branch) => git('diff', '--name-only', `main...${branch}`).split('\n'),
    stop() {
      server.close()
      rmSync(dir, { recursive: true, force: true })
    },
  }
}
