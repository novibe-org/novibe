# TypeScript

| Concern | Tool | Kept instead, when the repository has it |
|---|---|---|
| BDD runner | [cucumber-js](https://github.com/cucumber/cucumber-js), on [tsx](https://tsx.is) | — |
| Linter | [oxlint](https://oxc.rs/docs/guide/usage/linter) | ESLint; Biome's linter |
| Formatter | [Biome](https://biomejs.dev) | Prettier |
| Type checker | `tsc`, `strict` | — |
| Guards | `@novibe-org/gherkin-lint-plus`, `likec4`, `madr-lint@0.4.2` | — |
| CI | GitHub Actions: lint, typecheck, test | an existing workflow, with the missing steps added |

Offer Biome as the linter too, for a repository that wants one tool; oxlint is the default for its
speed and its rule coverage.

## Package manager

The lockfile decides: `pnpm-lock.yaml` pnpm, `yarn.lock` yarn, `bun.lock` or `bun.lockb` bun,
`package-lock.json` npm. None? npm. Dependencies are installed exact (`-E`), so a version changes
only by a commit.

```sh
npm i -D -E typescript @types/node tsx @cucumber/cucumber oxlint @biomejs/biome \
  likec4 @novibe-org/gherkin-lint-plus madr-lint@0.4.2
```

## Files

`tsconfig.json` — existing: set `"strict": true` and `"noEmit": true` once the driver agreed. New:

```json
{
  "compilerOptions": {
    "target": "ES2023",
    "module": "NodeNext",
    "moduleResolution": "NodeNext",
    "strict": true,
    "noEmit": true,
    "skipLibCheck": true,
    "types": ["node"]
  },
  "include": ["src", "test"]
}
```

`biome.json` — the formatter only; two spaces, so the files the base installs stay as they are.
With Biome as the linter, `"linter": { "enabled": true, "rules": { "recommended": true } }`.

```json
{
  "$schema": "./node_modules/@biomejs/biome/configuration_schema.json",
  "vcs": { "enabled": true, "clientKind": "git", "useIgnoreFile": true },
  "formatter": { "enabled": true, "indentStyle": "space", "indentWidth": 2, "lineWidth": 100 },
  "linter": { "enabled": false }
}
```

`.oxlintrc.json`:

```json
{
  "$schema": "./node_modules/oxlint/configuration_schema.json",
  "plugins": ["typescript", "unicorn", "oxc", "import"],
  "categories": { "correctness": "error", "suspicious": "error" }
}
```

`cucumber.json` — the step definitions and the World live in `test/`, outside `features/`: a
`spec:` commit touches only the spec, so code there could never be committed.

```json
{
  "default": {
    "paths": ["features/**/*.feature"],
    "import": ["test/support/**/*.ts", "test/steps/**/*.ts"]
  }
}
```

`package.json` scripts, with `"type": "module"`:

```json
{
  "lint": "oxlint --deny-warnings && biome format .",
  "format": "biome format --write .",
  "typecheck": "tsc",
  "test": "NODE_OPTIONS='--import tsx' cucumber-js"
}
```

`.gitignore`: `node_modules/`.

`.github/workflows/ci.yml` — for npm; pnpm adds `pnpm/action-setup@v4` before `setup-node` and
runs `pnpm install --frozen-lockfile`:

```yaml
name: ci

on:
  pull_request:
  push:
    branches: [main]

permissions:
  contents: read

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm run lint
      - run: npm run typecheck
      - run: npm test
```

## Proof

Plant each in turn, run the check, see it fail, remove it:

| Check | Plant | Run |
|---|---|---|
| Linter | `src/planted.ts`: `export function f() { debugger; }` | `oxlint --deny-warnings` |
| Formatter | `src/planted.ts`: `export const x   =  1` | `biome format .` |
| Type checker | `src/planted.ts`: `export function f(x) { return x; }` | `tsc` |
| BDD runner | `features/planted.feature`: an `@id:planted` feature whose one step has no definition | `npm test` |

A repository with no scenarios yet runs the BDD runner green with `0 scenarios`: the developer
step's first slice writes the World.
