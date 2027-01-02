# Go

Each tool starts from its own recommended setup; follow its docs, not a copy of them here. Only
what NoVibe needs on top is written below, with its reason.

| Concern | Tool | Start with | Kept instead, when the repository has it |
|---|---|---|---|
| BDD runner | [godog](https://github.com/cucumber/godog#running-godog-with-go-test), under `go test`, behind `bin/scenarios` | its docs | a godog suite already there, where it is |
| Linter | [golangci-lint](https://golangci-lint.run) v2 | its docs | an existing `.golangci.yml` (`.yaml`, `.toml`, `.json`); a v1 one is moved by `golangci-lint migrate` |
| Formatter | `gofmt`; [`goimports`](https://pkg.go.dev/golang.org/x/tools/cmd/goimports) if the repository uses it | — | — |
| Type checker | the compiler and [`go vet`](https://pkg.go.dev/cmd/vet) | — | — |
| Guards | `@novibe-org/gherkin-lint-plus`, `likec4`, `madr-lint@0.4.2` | — | — |
| CI | GitHub Actions `ci.yml`: lint, vet, scenarios | [setup-go](https://github.com/actions/setup-go) with `go-version-file: go.mod`; [golangci-lint-action](https://github.com/golangci/golangci-lint-action) | an existing workflow, with the missing steps added |

An acceptance suite in another repository, or one that runs only against a deployed environment,
stays as it is: a smoke check of the deployed system, not proof of a scenario. The scenarios and
`bin/scenarios` live in this repository.

## On top of the defaults

- **Exact versions** — a version changes only by a commit. `go.mod` pins godog and the Go
  version; a tool run by `go tool` (goimports) is added with `go get -tool <pkg>@<version>`.
  golangci-lint is the exception: [its docs](https://golangci-lint.run/docs/welcome/install/local/)
  advise against `go tool` and for the binary, so its exact version is written in the CI step's
  `version:` and in the README's install line.
- **Steps and the World live outside `features/`**: a `spec:` commit touches only `features/`, so
  code there could never be committed. They live in the package whose `_test.go` helpers start the
  service for the existing integration tests, since no other package can import a `_test.go` file;
  in `test/` only when there are none. A repository with such a package per domain: the first
  suite still owns every folder no other suite owns, so no feature goes unrun; a domain gets its
  own suite, owning `features/<domain>/`, when its first feature arrives. The World starts the
  service as those tests do, and helpers behind a build tag (`//go:build integration`) need it on the suite's file and in
  `bin/scenarios` (`go test -tags integration`).
- **A godog suite already there stays where it is**, with its World and steps: never move it. Each
  suite owns the folders under `features/` it runs today; the new suite owns every other file.
  Given files, a suite runs those it owns and skips (`t.Skip`) when it owns none; given none, it
  runs all it owns. Taking its `Paths` from `flag.Args()` is the only change it needs.
- **The new suite's `TestFeatures`**, in a `features_test.go`, is a
  [`godog.TestSuite`](https://pkg.go.dev/github.com/cucumber/godog#TestSuite) whose `Options`
  are:
  - `Paths: flag.Args()` — the files `bin/scenarios` was given; given none, the repository's
    `features/` relative to the package (`../features` from `test/`), less the folders
    another suite owns, and with no such folder yet, `t.Skip`: godog fails on a path that does not exist, and no scenario at all is green;
  - `Tags: "~@backlog"`;
  - `Strict: true` — without it, a scenario with an undefined or pending step passes;
  - `TestingT: t`.
- **A step fails its own scenario by returning an error, or through `godog.T(ctx)`** where an
  assertion library needs a `t` — never through the suite's `t`. `godog.T(ctx).Fatalf` fails only
  that scenario. The suite's `t` is only for what runs once before the scenarios, such as starting
  the service. Inside a step or a hook, its `Fatal` aborts the whole
  run (`subtest may have called FailNow on a parent test`), and no later scenario runs. A helper
  that takes `*testing.T` or `testing.TB` cannot take `godog.T(ctx)`. The step calls what that
  helper wraps and returns its error.
- **`bin/scenarios`** runs from the repository root and re-bases each file it is given there, as
  `go test` runs in the suite's package:

  ```sh
  #!/bin/sh
  cd "$(dirname "$0")/.." || exit
  root=$(pwd)
  for f in "$@"; do set -- "$@" "$root/$f"; shift; done
  pkgs=$(grep -rl --include='*_test.go' 'func TestFeatures(' . | xargs -n1 dirname | sort -u)
  export SCENARIO_RESULTS="$root/test/results"
  mkdir -p "$SCENARIO_RESULTS" && rm -f "$SCENARIO_RESULTS"/*.json "$SCENARIO_RESULTS/messages.ndjson"
  status=0
  go test $pkgs -count=1 -v -run '^TestFeatures$' -args "$@" || status=$?
  set -- "$SCENARIO_RESULTS"/*.json
  [ -e "$1" ] || exit $status
  jq -s --arg root "$root/" 'add | map(.uri |= (ltrimstr($root) | sub("^([.]{1,2}/)+"; "")))' "$@" |
    node_modules/.bin/json-to-messages > "$SCENARIO_RESULTS/messages.ndjson" || status=1
  exit $status
  ```

  It runs every package that has a `TestFeatures`, so a suite already there stays in the run;
  `-v` shows godog's summary on green too, which `go test` hides otherwise.

  A report written by a `Format` needs its directory first: godog does not create it, and the run
  fails.
- **The results as Cucumber Messages**, which every run keeps: godog cannot write them
  ([godog#341](https://github.com/cucumber/godog/issues/341)), so each suite writes Cucumber JSON
  and `bin/scenarios` converts it. In each suite's `Options`, with `SCENARIO_RESULTS` set,
  `Format` is `"pretty,cucumber:" + dir + "/<domain>.json"`, a name no other suite uses. The
  script merges the files with [`jq`](https://jqlang.org), which GitHub's runners have, as the
  converter takes only one, and makes their paths those of the repository.
- **The guards' tools and `@cucumber/json-to-messages` are devDependencies** of a `package.json` that holds only them
  (`"private": true`, exact versions, `node_modules/` ignored): each guard looks for its tool in
  `node_modules/.bin` and skips quietly without it.
- **What the pipeline runs**: lint (`golangci-lint run` and `test -z "$(gofmt -l .)"` —
  `gofmt -l` lists unformatted files but exits 0), vet (`go vet ./...`), and `bin/scenarios`.
- **On new code only**, when the driver declined the whole repository: `golangci-lint run
  --new-from-rev=<base>`, and `gofmt -l` on the Go files changed since `<base>` plus those not yet
  committed (`git ls-files --others --exclude-standard`), where `<base>` is the merge base with
  the default branch.

## Fault seeding

Each check must first fail on the fault it exists to catch. Seed each in a file
`seeded_fault.go` in an existing package, after its `package` line.

| Check | Seeded fault | Fails because |
|---|---|---|
| Linter | `import "os"` and `func F() { os.Remove("x") }` | its error is unchecked (`errcheck`; a config that leaves it out stays green — enable it) |
| Formatter | `var X   =  1` — exported, so no linter refuses it first | it is not formatted |
| Type checker | `var X int = "1"` | the compiler refuses a string as an `int` |
| Type checker | `import "fmt"` and `func F() { fmt.Printf("%d", "s") }` | `go vet` refuses the wrong verb |
| BDD runner | `features/seeded-fault.feature`: an `@id:seeded-fault` feature whose one step has no definition | `Strict` fails an undefined step |

`bin/scenarios` is proven three ways: red on that feature, green once it is tagged `@backlog`,
and given only that feature, it runs only that feature. No scenario at all is green, and has no
scenario in its results.
