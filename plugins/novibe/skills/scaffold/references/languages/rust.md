# Rust

Each tool starts from its own recommended setup; follow its docs, not a copy of them here. Only
what NoVibe needs on top is written below, with its reason.

| Concern | Tool | Start with | Kept instead, when the repository has it |
|---|---|---|---|
| BDD runner | the [`cucumber`](https://cucumber-rs.github.io/cucumber/main/quickstart.html) crate, under `cargo test` | its docs | — |
| Linter | [Clippy](https://doc.rust-lang.org/clippy/usage.html) | — | an existing `clippy.toml` or `[lints]` table |
| Formatter | [rustfmt](https://github.com/rust-lang/rustfmt#readme), by `cargo fmt` | — | an existing `rustfmt.toml` |
| Type checker | the compiler | — | — |
| Toolchain | [`rust-toolchain.toml`](https://rust-lang.github.io/rustup/overrides.html#the-toolchain-file) | — | an existing one |
| Guards | `@novibe-org/gherkin-lint-plus`, `likec4`, `madr-lint@0.4.2` | — | — |
| CI | GitHub Actions: lint, format, test | [setup-rust-toolchain](https://github.com/actions-rust-lang/setup-rust-toolchain) | an existing workflow, with the missing steps added |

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

  `tests/features.rs` runs
  `World::cucumber().fail_on_skipped().run_and_exit("features")` — the path is relative to the
  crate's root, where `cargo test` runs it. In a workspace, the target belongs to the crate that
  serves the scenarios.
- **`fail_on_skipped()`** — without it, a step with no definition is skipped, and the run passes.
- **The World wraps the integration tests' helpers** in `tests/` — the service is started
  locally the way those tests start it, never reached in a shared environment.
- **Warnings fail the lint** — Clippy's docs set `build.warnings = "deny"` (Cargo 1.97 on;
  `CARGO_BUILD_WARNINGS=deny`), and `-D warnings` before it; the CI action sets the first by
  default.
- **The guards' tools are devDependencies** of a `package.json` that holds only them
  (`"private": true`, exact versions, `node_modules/` ignored): each guard looks for its tool in
  `node_modules/.bin` and skips quietly without it.
- **What the pipeline runs**: lint (`cargo clippy --all-targets`, warnings denied as above),
  format (`cargo fmt --all -- --check`), test (`cargo test`).

## Result format

The crate writes Cucumber JSON (feature `output-json`, `writer::Json`) and JUnit XML
(`output-junit`, `writer::JUnit`). It does not write
[Cucumber Messages](https://github.com/cucumber/messages); a tool that wants them gets the JSON.

## Fault seeding

A check wired wrong stays green on everything — a linter pointed at no files, a runner that finds
no steps — and nobody notices. So each check is first run on a fault seeded on purpose, the one it
exists to catch, and must fail; then the fault is removed. Seed each in `src/seeded_fault.rs`,
declared by `mod seeded_fault;`.

| Check | Seeded fault | Fails because |
|---|---|---|
| Linter | `pub fn f() -> f64 { 3.14 }` | `clippy::approx_constant`, a correctness lint, denies it |
| Formatter | `pub const X: i32   =  1;` | it is not formatted |
| Type checker | `pub fn f() -> i32 { "1" }` | the compiler refuses a `&str` as an `i32` |
| BDD runner | `features/seeded-fault.feature`: an `@id:seeded-fault` feature whose one step has no definition | `fail_on_skipped()` fails an undefined step |

A repository with no scenarios yet gets the target and an empty World: the developer step's first
slice fills it.
