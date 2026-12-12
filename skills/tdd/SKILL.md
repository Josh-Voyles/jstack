---
name: tdd
description: "Fix a bug test-first with a focused failing regression test when cheap locally. Use for /tdd."
disable-model-invocation: true
---

# TDD Bug Fix

When fixing a bug with a clear, cheap local test path, prove the broken behavior fails before changing production code, then verify it passes after the fix. Cheap local paths include standard unit tests as well as offline infra and automation tests: CDK `Template.fromStack` assertions, `pytest` with `botocore.stub.Stubber` or `moto`, `bats` for Bash scripts, and schema or lint assertions, so CDK, Python, and shell defects are not skipped unnecessarily.

Skip adding a new test when it would require broad harness setup, brittle mocks, slow live end-to-end infrastructure, production-only state, vague repro steps, or heavy fixture churn. Prefer no new test over a bad mock-heavy or implementation-coupled test; use the closest executable regression check (targeted script, repro command, browser automation, snapshot/log assertion) instead.

## Workflow

1. **Understand the bug.** Identify intended behavior, current behavior, affected path, and smallest observable reproduction.
2. **Pick the narrowest executable check.** Reuse the closest existing unit, offline infra/automation, component, or regression suite; don't invent a framework for one bug.
3. **Write the failing test first.** Assert observable behavior ([**test-behavior-not-implementation**](../dev-mode/references/principles/test-behavior-not-implementation.md)), not internal details.
4. **Confirm it fails before fixing.** Run the new test and verify it fails for the intended reason; fix the test if it passes or fails for an unrelated cause.
5. **Fix and rerun.** Land the smallest production fix preserving nearby contracts, then rerun the test and nearby suite. Never weaken existing assertions unless intended behavior genuinely changed.

## Final Response

Report evidence, not just outcome:
- Failing-before test/check and the exact failure produced (or why failing-before was impractical and which regression check ran instead).
- Passing-after run and any nearby validation performed.
