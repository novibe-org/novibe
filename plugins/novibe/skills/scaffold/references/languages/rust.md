# Rust

Each tool starts from its own recommended setup; follow its docs, not a copy of them here. Only
what NoVibe needs on top is written below, with its reason.

| Concern | Tool | Start with | Kept instead, when the repository has it |
|---|---|---|---|
| BDD runner | the [`cucumber`](https://cucumber-rs.github.io/cucumber/main/quickstart.html) crate, under `cargo test`, behind `bin/scenarios` | its docs | — |
| Linter | [Clippy](https://doc.rust-lang.org/clippy/usage.html) | — | an existing `clippy.toml` or `[lints]` table |
| Formatter | [rustfmt](https://github.com/rust-lang/rustfmt#readme), by `cargo fmt` | — | an existing `rustfmt.toml` |
| Type checker | the compiler | — | — |
| Toolchain | [`rust-toolchain.toml`](https://rust-lang.github.io/rustup/overrides.html#the-toolchain-file) | — | an existing one |
| Guards | `@novibe-org/gherkin-lint-plus`, `likec4`, `madr-lint@0.4.2` | — | — |
| CI | GitHub Actions `ci.yml`: lint, format, scenarios | [setup-rust-toolchain](https://github.com/actions-rust-lang/setup-rust-toolchain) | an existing workflow, with the missing steps added |

An acceptance suite in another repository, or one that runs only against a deployed environment,
stays as it is: a smoke check of the deployed system, not proof of a scenario. The scenarios and
`bin/scenarios` live in this repository.

## On top of the defaults

- **Exact versions** — a version changes only by a commit. `rust-toolchain.toml` pins the
  toolchain to an exact release (`channel = "1.x.y"`, `components = ["clippy", "rustfmt"]`);
  rustup and the CI action both read it. `Cargo.lock` is committed.
- **Steps and the World live outside `features/`**, in `tests/`: a `spec:` commit touches only
  `features/`, so code there could never be committed. The runner is its own test target, so
  Cucumber prints its own output instead of libtest's:

  ```toml
  [[test]]
  name = "features"
  harness = false
  ```

  In a workspace, the target belongs to the crate that serves the scenarios.
- **`tests/features.rs`** has an async `main` (`#[tokio::main]`, or `futures::executor::block_on`)
  that runs `World::cucumber().fail_on_skipped().run_and_exit("features")` — the path is
  relative to the crate's root.
- **The results as Cucumber Messages**, which every run keeps: the crate cannot write them
  ([cucumber#169](https://github.com/cucumber-rs/cucumber/issues/169)), so it writes Cucumber JSON
  and `bin/scenarios` converts it. With the crate's feature `output-json`, and `SCENARIO_RESULTS`
  naming the file, or `/dev/null` without it:

  ```rust
  .with_writer(
      writer::Basic::raw(io::stdout(), writer::Coloring::Auto, 0)
          .summarized()
          .tee::<World, _>(writer::Json::for_tee(file))
          .normalized(),
  )
  ```

  The crate's JSON leaves out where a step is defined, and the converter takes such a step for
  undefined, so the script adds it to each step that ran.
- **`fail_on_skipped()`** — without it, a step with no definition is skipped, and the run passes.
  The crate has no pending state, only skipped; no scenario may carry `@allow.skipped`, which
  lets it pass skipped.
- **The World wraps the integration tests' helpers**, moved to `tests/common/` so both targets
  use them, and starts the service as those tests do. Scenarios run 64 at a time by default:
  give each its own database in `#[world(init = …)]`, or run them one at a time
  (`--concurrency 1`).
- **`bin/scenarios`** leaves out `@backlog` and runs each file it is given. `--input` takes one
  glob, matched from the crate's root: an absolute path matches nothing, and the run passes with
  0 features. A file that does not exist is red, so a typo cannot pass:

  ```sh
  #!/bin/sh
  cd "$(dirname "$0")/.." || exit
  results=$(pwd)/test/results
  mkdir -p "$results" && rm -f "$results"/*.json "$results/messages.ndjson"
  n=0
  run() {
    n=$((n + 1))
    SCENARIO_RESULTS="$results/$n.json" cargo test --test features -- --tags 'not @backlog' "$@"
  }
  status=0
  [ $# -gt 0 ] || run || status=1
  for f in "$@"; do
    [ -f "$f" ] || { echo "bin/scenarios: no such feature file: $f" >&2; status=1; continue; }
    run --input "$f" || status=1
  done
  set -- "$results"/*.json
  [ -e "$1" ] || exit $status
  jq -s 'add | map(.uri |= sub("^([.]{1,2}/)+"; "") | .elements[]?.steps[]? |=
    if .result.status == "undefined" then . else .match.location //= "tests/features.rs" end)' "$@" |
    node_modules/.bin/json-to-messages > "$results/messages.ndjson" || status=1
  exit $status
  ```

- **Warnings fail the lint** — Clippy's docs set `build.warnings = "deny"` (Cargo 1.97 on;
  `CARGO_BUILD_WARNINGS=deny`), and `-D warnings` before it; the CI action sets the first by
  default.
- **The guards' tools and `@cucumber/json-to-messages` are devDependencies** of a `package.json` that holds only them
  (`"private": true`, exact versions, `node_modules/` ignored): each guard looks for its tool in
  `node_modules/.bin` and skips quietly without it.
- **What the pipeline runs**: lint (`cargo clippy --all-targets`, warnings denied as above),
  format (`cargo fmt --all -- --check`), and `bin/scenarios`.

## Fault seeding

Each check must first fail on the fault it exists to catch. Seed each in `src/seeded_fault.rs`,
declared by `pub mod seeded_fault;` — public, so no `dead_code` warning fails it first.

| Check | Seeded fault | Fails because |
|---|---|---|
| Linter | `pub fn f() -> i32 { return 1; }` | `clippy::needless_return` warns, and warnings are denied — proving the denial too |
| Formatter | `pub const X: i32   =  1;` | it is not formatted |
| Type checker | `pub fn f() -> i32 { "1" }` | the compiler refuses a `&str` as an `i32` |
| BDD runner | `features/seeded-fault.feature`: an `@id:seeded-fault` feature whose one step has no definition | `fail_on_skipped()` fails an undefined step |

`bin/scenarios` is proven three ways: red on that feature, green once it is tagged `@backlog`,
and given only that feature, it runs only that feature. No scenario at all is green, and has no
scenario in its results.
