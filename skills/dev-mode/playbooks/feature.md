### Feature

**You own the design. Plan, review, verify.** Delegate implementation. Stay in the lead.

1. Trace the affected subsystem and start from a clean branch or git worktree off trunk.
2. `architect` for the shape.
3. Write the throughput checkpoint. When the feature is single-file with no fan-out, write a single line `single owner: <reason>` instead of the four-item checklist. Otherwise write the four checklist items (keeping any dimension that genuinely does not apply as `n/a: <reason>` rather than dropping it):
   - **Blocking first steps.** Gates run before fan-out.
   - **Independent workstreams.** Disjoint files, services, or layers parallelize. Shared writes serialize.
   - **Shared mutable state.** Default to splitting the target (the [**separate-before-serializing-shared-state**](../references/principles/separate-before-serializing-shared-state.md) principle). Serialize only for real invariants.
   - **Smallest safe decomposition.** If one worker is best, name why.
4. Delegate code-writing to a subagent with a specific scope (file paths, named data shape and its organizing structure per [**model-the-domain**](../references/principles/model-the-domain.md), a state machine over scattered booleans, a table/registry over branching, a typed model over repeated shape assumptions, chosen before the delegate writes logic, and success criteria). When the implementation admits multiple valid shapes (error handling, abstraction layer, test structure), delegate via the **war-game** skill instead so the runners surface the alternatives and the cross-judge guards the pick. Mandatory by default (Laziness Protocol does not override review separation), with one objective bypass: **single-file edits of ≤30 changed lines with no public API or cross-boundary change** may be implemented directly by the parent (still stripping slop and running all gates). A subagent forbidden to spawn satisfies this by owning the diff directly with the same review separation. No "standing by" reply that waits on a nested agent. Surgical edits, re-ground against the source for upstream-derived files. Port shared-primitive improvements to all consumers and verify each. Commit liberally.
5. Verify on the matching surface. "Inconclusive" or wrong-surface is not a pass. Flag it.
6. Rebase into small, ordered commits. Stack follow-ups.
   Use the [**sequence-verifiable-units**](../references/principles/sequence-verifiable-units.md) principle, building, verifying, and committing each small unit before the next.
7. If the design is contested, `break-this` before shipping.
8. Run [**Open PR**](./open-pr.md).

Code-coupled work (one feature, one migration) goes to a single owner with the checkpoint inline. That owner fans out internally after the blocking phase. Parent-level fan-out is for slices that produce independent artifacts (audits, cross-subsystem investigations, competing experiments). Rewrite the checkpoint at phase boundaries. Spawn a fresh owner rather than chaining interrupts.

**Reply:** what you built, what you chose and why, the throughput checkpoint, open decisions. Tables for design alternatives.
