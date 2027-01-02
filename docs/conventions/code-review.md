# Code review

**A slice is reviewed before its pull request goes ready, not on GitHub.** The `developer` step
has reviewer agents review it locally, on the driver's Claude subscription — in parallel, and
each in a context of its own, not the one that wrote the code:

- [`security-review`](../../plugins/novibe/agents/security-review.md) — the diff, with Cloudflare's
  [`security-audit`](https://github.com/cloudflare/security-audit-skill)
- [`architecture-review`](../../plugins/novibe/agents/architecture-review.md) — the code against
  the model and the ADRs
- [`clean-code-review`](../../plugins/novibe/agents/clean-code-review.md) — the code by
  [Clean Code](../../plugins/novibe/references/clean-code.md)'s heuristics, the same the developer
  refactors by, each finding cited by its ID

A key decision, one that needs an ADR or contradicts or replaces one, is reviewed earlier, in the `architect`
step before the driver is asked about it: [`design-review`](../../plugins/novibe/agents/design-review.md)
challenges the design by the
[architecture smells](../../plugins/novibe/references/architecture-smells.md), each finding cited by its ID. No ADR, no design review. Whether the code then follows it is `architecture-review`'s.

The reviewers only report. Which ones a slice's code calls for, and how their findings are fixed and
posted on the pull request, are steps 6 and 7 of the
[`developer`](../../plugins/novibe/skills/developer/SKILL.md) step.

**The driver merges.** They read the spec, the design and the findings comment, not the whole
diff; no agent merges.

[`plugins/novibe/evals/`](../../plugins/novibe/evals/) checks the `developer` step's judgment: the
`security-audit` cases which slices get a security review, the `architecture-review` case that
code contradicting the model the slice just changed is fixed, not the model.
