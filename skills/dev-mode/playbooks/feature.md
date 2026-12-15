### Feature

**You own the design and verification.** Follow [Safety Gates](../references/safety-gates.md) and the [delegation rules](../SKILL.md#subagents).

1. Trace the affected subsystem and check the starting state in the authorized workspace. Write a two-line MVP cut per [Minimal Viable Product](../references/principles/minimal-viable-product.md) naming what is in scope for this slice, what is deferred, and the minimum permissions, accounts, or credentials required when access changes per [Least Privilege](../references/principles/least-privilege.md).
2. `architect` for the shape.
3. Write the throughput checkpoint. When the feature is single-file with no fan-out, write a single line `single owner: <reason>` instead of the four-item checklist. Otherwise write the four checklist items (keeping any dimension that genuinely does not apply as `n/a: <reason>` rather than dropping it):
   - **Blocking first steps.** Gates run before fan-out.
   - **Independent workstreams.** Disjoint files, services, or layers parallelize. Shared writes serialize.
   - **Shared mutable state.** Default to splitting the target (the [**separate-before-serializing-shared-state**](../references/principles/separate-before-serializing-shared-state.md) principle). Serialize only for real invariants.
   - **Smallest safe decomposition.** If one worker is best, name why.
4. Implement the [smallest complete change](../references/principles/laziness-protocol.md), including affected consumers. When delegating, give each owner the file paths, [data model](../references/principles/model-the-domain.md), scope, and success criteria. Use **war-game** when comparing independent designs would settle a real choice.
5. [Verify the behavior](../references/principles/prove-it-works.md) for each affected consumer. Name any checks that couldn't run.
6. [Check each unit](../references/principles/sequence-verifiable-units.md) before building on it. Commit or rebase only when authorized.
7. If the design is contested, `break-this` before shipping.
8. Follow [**Open PR**](./open-pr.md) when requested.

Code-coupled work (one feature, one migration) goes to a single owner with the checkpoint inline. That owner fans out internally after the blocking phase. Parent-level fan-out is for slices that produce independent artifacts (audits, cross-subsystem investigations, competing experiments). Rewrite the checkpoint at phase boundaries. Spawn a fresh owner rather than chaining interrupts.

**Reply:** what you built, what you deferred, what you chose and why, the throughput checkpoint, open decisions. Tables for design alternatives.
