---
name: tdd
description: "Fix a bug test-first with a focused failing regression test when cheap locally. Use for /tdd."
disable-model-invocation: true
---

# TDD Bug Fix

When a bug has a cheap local test path, show the failure before changing production code, then verify the fix. An existing unit test, fixture replay, rendered configuration assertion, or shell command may already cover the regression.

Skip adding a new test when it would require broad harness setup, brittle mocks, slow live end-to-end infrastructure, production-only state, vague repro steps, or heavy fixture churn. Prefer no new test over a bad mock-heavy or implementation-coupled test; use the closest executable regression check (targeted script, repro command, browser automation, snapshot/log assertion) instead.

## Workflow

1. **Understand the bug.** Identify intended behavior, current behavior, affected path, and smallest observable reproduction.
2. **Pick the narrowest executable check.** Reuse the closest existing unit, offline infra/automation, component, or regression suite; don't invent a framework for one bug.
3. **Add a failing test only for a coverage gap.** Assert observable behavior ([**test-behavior-not-implementation**](../dev-mode/references/principles/test-behavior-not-implementation.md)), not internal details.
4. **Confirm it fails before fixing.** Verify the check fails for the intended reason. If a prerequisite is missing, [report the gap](../dev-mode/references/principles/prove-it-works.md).
5. **Fix and rerun.** Land the smallest production fix preserving nearby contracts, then rerun the test and nearby suite. Never weaken existing assertions unless intended behavior genuinely changed.

## Final Response

Report evidence, not just outcome:
- Failing-before test/check and the exact failure produced (or why failing-before was impractical and which regression check ran instead).
- Passing-after run and any nearby validation performed.
