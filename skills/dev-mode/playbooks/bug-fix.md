### Bug fix

Make the smallest change the evidence justifies. When evidence refutes a hypothesis, revert only your own changes motivated by it.

1. Reproduce the symptom using the project's verifier or real driver when safe. If blocked, follow [Prove It Works](../references/principles/prove-it-works.md) and check saved inputs, artifacts, or source instead.
2. Trace the affected subsystem and use [**why**](../../why/SKILL.md) for regression history. Pick the observation that rules out the most competing explanations. If you cannot establish the mechanism, report the missing evidence instead of guessing.
3. Fix the cause in the authorized workspace under [Safety Gates](../references/safety-gates.md). Trace callers before editing shared code. For a change across function boundaries, use [architect](../../architect/SKILL.md). When there's a cheap local check, follow [tdd](../../tdd/SKILL.md) before editing. Add a regression test only for a gap. Follow the [delegation rules](../SKILL.md#subagents) when assigning work.
4. Repeat the original check. Label an unavailable reproduction as unverified. When a regression test was needed and commits are authorized, commit it with the fix.
5. Follow [Open PR](./open-pr.md) within scope.

**Reply:** symptom, cause, fix, before/after evidence, and any verification gaps.
