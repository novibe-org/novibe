# Go

Each tool starts from its own recommended setup; follow its docs, not a copy of them here. Only
what NoVibe needs on top is written below, with its reason.

| Concern | Tool | Start with | Kept instead, when the repository has it |
|---|---|---|---|
| BDD runner | [godog](https://github.com/cucumber/godog#running-godog-with-go-test), under `go test` | its docs | — |
| Linter | [golangci-lint](https://golangci-lint.run) v2 | its docs | an existing `.golangci.yml` (`.yaml`, `.toml`, `.json`); a v1 one is moved by `golangci-lint migrate` |
| Formatter | `gofmt`; [`goimports`](https://pkg.go.dev/golang.org/x/tools/cmd/goimports) if the repository uses it | — | — |
| Type checker | the compiler and [`go vet`](https://pkg.go.dev/cmd/vet) | — | — |
| Guards | `@novibe-org/gherkin-lint-plus`, `likec4`, `madr-lint@0.4.2` | — | — |
| CI | GitHub Actions: lint, vet, test | [setup-go](https://github.com/actions/setup-go) with `go-version-file: go.mod`; [golangci-lint-action](https://github.com/golangci/golangci-lint-action) | an existing workflow, with the missing steps added |

## On top of the defaults

- **Exact versions** — a version changes only by a commit. `go.mod` pins godog and the Go
  version; a tool run by `go tool` (goimports) is added with `go get -tool <pkg>@<version>`.
  golangci-lint is the exception: [its docs](https://golangci-lint.run/docs/welcome/install/local/)
  advise against `go tool` and for the binary, so its exact version is written in the CI step's
  `version:` and in the README's install line.
- **Steps and the World live outside `features/`**, in `test/`: a `spec:` commit touches only
  `features/`, so code there could never be committed. `test/features_test.go` holds
  `TestFeatures`, a [`godog.TestSuite`](https://pkg.go.dev/github.com/cucumber/godog#TestSuite)
  with `Paths: []string{"../features"}` (`go test` runs in the package's directory) and
  `TestingT: t`.
- **`Strict: true`** — without it, godog passes a scenario whose step has no definition.
- **The service is started locally for the scenarios** — in the suite's `BeforeSuite`, or
  `httptest.NewServer` on its handler; the steps talk to it, never to a shared environment.
- **The guards' tools are devDependencies** of a `package.json` that holds only them
  (`"private": true`, exact versions, `node_modules/` ignored): each guard looks for its tool in
  `node_modules/.bin` and skips quietly without it.
- **What the pipeline runs**: lint (`golangci-lint run` and `test -z "$(gofmt -l .)"` —
  `gofmt -l` lists unformatted files but exits 0), vet (`go vet ./...`), test (`go test ./...`).

## Result format

godog writes Cucumber JSON (`cucumber`) and JUnit XML (`junit`), several at once:
`Format: "pretty,cucumber:report/cucumber.json,junit:report/junit.xml"`. It does not write
[Cucumber Messages](https://github.com/cucumber/messages); a tool that wants them gets the
JSON.

## Fault seeding

A check wired wrong stays green on everything — a linter pointed at no files, a runner that finds
no steps — and nobody notices. So each check is first run on a fault seeded on purpose, the one it
exists to catch, and must fail; then the fault is removed. Seed each in a file `seeded_fault.go`
in an existing package, with that package's name.

| Check | Seeded fault | Fails because |
|---|---|---|
| Linter | `func F() { os.Remove("x") }` | its error is unchecked (`errcheck`; a config that leaves it out stays green — enable it) |
| Formatter | `var x   =  1` | it is not formatted |
| Type checker | `var X int = "1"` | the compiler refuses a string as an `int` |
| Type checker | `func F() { fmt.Printf("%d", "s") }` | `go vet` refuses the wrong verb |
| BDD runner | `features/seeded-fault.feature`: an `@id:seeded-fault` feature whose one step has no definition | `Strict` fails an undefined step |

A repository with no scenarios yet runs the BDD runner green with `0 scenarios`: the developer
step's first slice writes the World.
