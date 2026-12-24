# TypeScript

Each tool starts from its own recommended setup, by its init command; follow its docs, not a copy
of them here. Only what NoVibe needs on top is written below, with its reason.

| Concern | Tool | Start with | Kept instead, when the repository has it |
|---|---|---|---|
| BDD runner | [cucumber-js](https://github.com/cucumber/cucumber-js/blob/main/docs/transpiling.md), on [tsx](https://tsx.is) | its docs | — |
| Linter | [oxlint](https://oxc.rs/docs/guide/usage/linter) | `oxlint --init` | ESLint; Biome's linter |
| Formatter | [Biome](https://biomejs.dev/guides/getting-started/) | `biome init` | Prettier |
| Type checker | [`tsc`](https://www.typescriptlang.org/tsconfig/) | `tsc --init` | an existing `tsconfig.json` |
| Guards | `@novibe-org/gherkin-lint-plus`, `likec4`, `madr-lint@0.4.2` | — | — |
| CI | GitHub Actions `ci.yml`: lint, typecheck, test | [setup-node](https://github.com/actions/setup-node) | an existing workflow, with the missing steps added |

Offer Biome as the linter too, for a repository that wants one tool; oxlint is the default.

The package manager is the one the lockfile names; none, npm.

## On top of the defaults

- **Exact versions** (`-E`): a version changes only by a commit.
- **Strict types** — `tsc --init` turns `strict` on; in an existing `tsconfig.json`, only once the
  driver agreed.
- **One linter** — with oxlint, Biome's linter is off: `"linter": { "enabled": false }`.
- **Biome leaves the base alone** — exclude the files `scaffold.sh` installs
  (`!.claude/settings.json`, `!.gherkin-lintrc`, `!.madrlintrc.json` in `files.includes`):
  reformatted, they no longer match the release, and the next run reports them as `differs`.
- **Step definitions and the World live in `test/`**, never in `features/`: a `spec:` commit
  touches only `features/`, so code there could never be committed. In `cucumber.json`:
  `"import": ["test/support/**/*.ts", "test/steps/**/*.ts"]`.
- **A slice adds files, never edits shared wiring** — the `import` globs above are what let two
  slices be built at once without colliding: a new slice drops its steps into a new file under the
  glob, and cucumber finds it; nothing lists the step files by hand for a slice to edit. The
  `scenarios` guard's dry run globs the same way. A runner that registers steps explicitly (not
  cucumber-js) gets the same property from a `register*`-hook auto-discovery, never one
  hand-edited `initScenario` every slice has to touch.
- **Driving a terminal-bound system under test** — a promise that only holds on a real terminal (a
  TUI, a session that survives a dropped connection, a command that refuses a pipe) is driven from
  the World through a pseudo-terminal, not a plain child process:
  [`node-pty`](https://github.com/microsoft/node-pty) spawns the system under test on a pty the
  step can write to, read from and kill to simulate a dropped connection. One pty helper in
  `test/support/`, reused — never a reinvented shim per scenario. The proof is infrastructure-bound,
  so `@tier:on-demand`; where the runner has no controlling terminal (bare CI), the scenario is
  `@needs:pty` until one does.
- **A dry run the `scenarios` guard can read** — in `.novibe.yml`,
  `dry_run: NODE_OPTIONS='--import tsx' npx cucumber-js --dry-run --tags 'not @backlog'`. Cucumber's
  dry run defines no step and runs nothing; it reports any step with no definition as `UNDEFINED`,
  with `@backlog` (unwritten) excluded. The guard runs it so a written scenario missing a step — a
  `@needs:`-blocked one included — is caught, while an unwritten `@backlog` is not.
- **The guards' tools are devDependencies** — each guard skips quietly without its tool.
- **Scripts the pipeline runs**: `lint` (`oxlint --deny-warnings && biome format .`), `typecheck`
  (`tsc --noEmit`), `test` (`NODE_OPTIONS='--import tsx' cucumber-js`).
- **The results as Cucumber Messages**, which every run keeps: in `cucumber.json`,
  `"format": ["progress", "message:test/results/messages.ndjson"]`.

## Fault seeding

A check wired wrong stays green on everything — a linter pointed at no files, a runner that finds
no steps — and nobody notices. So each check is first run on a fault seeded on purpose, the one it
exists to catch, and must fail; then the fault is removed.

| Check | Seeded fault | Fails because |
|---|---|---|
| Linter | `src/seeded-fault.ts`: `export function f() { debugger; }` | a correctness rule forbids it |
| Formatter | `src/seeded-fault.ts`: `export const x   =  1` | it is not formatted |
| Type checker | `src/seeded-fault.ts`: `export function f(x) { return x; }` | strict forbids an implicit `any` |
| BDD runner | `features/seeded-fault.feature`: an `@id:seeded-fault` feature whose one step has no definition | the scenario cannot run |

A repository with no scenarios yet runs the BDD runner green with `0 scenarios`: the developer
step's first slice writes the World.
