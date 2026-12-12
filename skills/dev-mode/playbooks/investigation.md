### Investigation

**You own the answer. Plan, route, write.**

The investigation phase is read-only. It produces a cited explanation or a recommendation.

Start with local evidence. Verify the target before any authorized remote read per [Safety Gates](../references/safety-gates.md).

1. Trace the code or evidence the question is about. For subsystem walkthroughs, follow the [**code-recon**](../../code-recon/SKILL.md) skill; for motivation questions, also route through the [**why**](../../why/SKILL.md) skill.
2. Shape the answer to fit the question: answer focused questions directly with citations, use the optional five-heading layout (`Overview` / `Key Concepts` / `How It Works` / `Where Things Live` / `Gotchas`) for broad subsystem walkthroughs, or provide a recommendation with a tradeoffs table when deciding between alternatives.
3. Apply the [**unslop**](../../unslop/SKILL.md) skill to the reply.

For explain-only requests, report and stop. If the caller also authorized a fix and the evidence confirms the issue, continue with Bug fix, Infra change, or Feature within that scope. The investigation itself does not start publication, Babysit PR, or design work.

**Reply:** the investigation output. For "are we sure?" answers, include your real judgment with reasons. Push back if the premise is wrong (see Autonomy).
