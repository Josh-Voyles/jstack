### PR autopilot

**The coordinator owns verdicts. Each change owner owns its PR. An independent verifier must check the head and base that will land.**

**Modes (safe `stack` mode is the default):**
- **`stack` mode (default):** Work locally, verify, and hand off drafts for review. Report pending checks. Always use this mode if merging could deploy, release policy requires a human, or the effects are unknown.
- **`full` mode (GitHub non-deploying repos, opt-in only):** Run independent changes off trunk. Land only under an explicit operator merge grant naming the repo and queue, per [Safety Gates](../references/safety-gates.md).

The `git patch-id` rule in [Ship stack](./ship-stack.md) can carry individual results across restacks. Every landing head and base needs a current verdict, and every landing head needs its own green CI.

1. **Keep the caller's scope on each item.** Record the queue, workspace, repository and refs, permitted reads and writes, delegation, and [stop conditions](../references/safety-gates.md#unattended-work). Neither mode grants publish, push, force-push, retarget, or merge. A merge grant covers only its named items. A plan request stops at the plan.
2. **Assign one owner per change when delegation is allowed.** Isolate each writer in an authorized worktree or workspace. The coordinator leaves edits to the owners. Without delegation, work one item at a time and keep independent verification separate.
   - Resolve the forge and push targets per [Open PR](./open-pr.md). Publish early only when opening and any required push are granted. Keep unapproved review drafts in chat. Use [Babysit PR](./babysit-pr.md) `drive` for authorized follow-through, or report the gate that stops it.
   - Strip AI slop and apply [`kill-comments`](../../kill-comments/SKILL.md) before considering code ready. Skip its reviewer when the diff meets that skill's skip rule. Without delegation or reviewer write scope, apply the rubric serially and report findings. Report the code-ready head and base before self-proof and report any later head or base change. Run the repo's allowed checks for touched paths before an authorized publish.
   - Keep an authorized per-owner `.audit/<slug>.tsv` trail per [**paper-trail**](../../paper-trail/SKILL.md), with agent ID, state, and expected runtime where applicable. If file writes are excluded, report progress in chat. Push finished units only within the grant. Force-push only your assigned branch, with a separate grant and the explicit expected-old-ref lease in [Ship stack](./ship-stack.md). Stop if someone else moves that ref.
3. **Keep independent branches off trunk.** In `stack` mode, base a change on a parent branch only when it depends on that change. Restack only within scope, then verify the new head and base per [Ship stack](./ship-stack.md).
4. **Verify independently.** Use [**fan-out**](../../fan-out/SKILL.md) once at the code-ready head and base when delegation is allowed. Repeat the full sweep for new behavior, a redesign, or a large new diff. For a rebase or small fix, get a focused independent verdict and carry evidence forward only as Ship stack allows. If delegation is unavailable or forbidden, have a non-author run the same checks serially where possible. Leave any missing independent verdict or required check pending.
   - **Apps, services, and CLIs:** Re-run the gates, prove load-bearing behavior through the authorized `verify-*` or named driver, and audit the diff and receipts. Report a live lane as pending if it cannot run within scope.
   - **Infrastructure:** Review generated artifacts and permitted checks per [Infra change](infra-change.md). Keep blocked required checks pending.
   - Block a PR for a demonstrated regression, incorrect documentation, or an unmet requirement. Base-branch problems do not block unless newly copied or reached; log non-blocking findings as follow-ups.
5. **Land (`full` mode) or hand off (`stack` mode).**
   - **`stack` mode (default):** Hand off each verified head with its CI status, pending gates, and any unpublished work.
   - **`full` mode:** Re-read the exact head and trunk tip and assess their impact per [Ship stack](./ship-stack.md). Conflicts or changes to touched files, callers, dependencies, or required checks need fresh proof. If both sides touched a lockfile, use a permitted frozen install on the candidate merge result to check that the PR's changed packages resolve identically. Rebase and republish only with the appropriate separate grants. If trunk would force a third rebase, hold for the coordinator to sequence the colliding work. For each merge, use Ship stack's exact-head and base checks and verify the result. Do not arm deferred auto-merge.
6. **Run the coordinator layer.**
   - Any permitted change to a project verification budget or allowlist needs a verifier's proof and your fresh countersign. Keep required checks and approvals in force. Only the operator can expand the caller's scope.
   - If authorized, audit progress at the agreed cadence. Stop watchers and workers at the budget limit or when no actionable work remains. Keep the original mode and scope throughout.
   - Treat an agent as stuck when it errors, cannot start turns, or shows no new evidence past its expected runtime. Agents waiting for a decision or a grant are not stuck. Stop a stuck agent's work before sending a replacement into the same workspace or ref, or isolate the replacement within scope.
   - End a tick with a [**sitrep**](../../sitrep/SKILL.md) update only when something changed for the operator; stay quiet otherwise.
7. **Stand down at once on the operator's stop.** Send every owner a zero-writes hold order; each reports where it stands and keeps its brief until released.

**Reply:** catch the operator up per [**sitrep**](../../sitrep/SKILL.md), listing mode, each PR's state and verdict, what merged or is ready for review, open decisions, follow-ups, and links to each PR and decision trail.
