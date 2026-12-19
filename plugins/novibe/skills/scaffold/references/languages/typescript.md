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
| CI | GitHub Actions `ci.yml`: lint, typecheck, test, and the results uploaded | [setup-node](https://github.com/actions/setup-node) | an existing workflow, with the missing steps added |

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
- **The guards' tools are devDependencies** — each guard skips quietly without its tool.
- **Scripts the pipeline runs**: `lint` (`oxlint --deny-warnings && biome format .`), `typecheck`
  (`tsc --noEmit`), `test` (`NODE_OPTIONS='--import tsx' cucumber-js`).
- **Every run keeps its results** — the record of which scenarios the commit passed, readable by
  any tool that reads [Cucumber Messages](https://github.com/cucumber/messages), the
  [cockpit](https://github.com/novibe-org/cockpit#-connect-a-repository) among them. In
  `cucumber.json`: `"format": ["progress", "message:test/results/messages.ndjson"]`, with
  `test/results/` in `.gitignore`. `.github/workflows/ci.yml` runs on every push to the default
  branch and on pull requests, and uploads that file as the artifact `test-results` with
  `actions/upload-artifact`, `if: always()`: a run whose tests fail is the one whose results
  matter most.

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
| Results | the BDD runner's seeded fault | `test/results/messages.ndjson` holds a `testStepFinished` with the status `UNDEFINED` |

A repository with no scenarios yet runs the BDD runner green with `0 scenarios`: the developer
step's first slice writes the World.
