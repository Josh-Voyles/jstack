### Infra change

Use for provisioning, configuration management, infrastructure as code, and changes to networking or access policy. Follow [Safety Gates](../references/safety-gates.md). Reviewing a proposed change doesn't require access to its destination.

1. **Trace the change.** Identify the intended environment from the request and project files. Inspect the build system, inventory, configuration sources, consumers, and implicit dependencies. Use [blast-radius](../../blast-radius/SKILL.md) for risky changes. For a bug, look for a local repro; for a refactor, capture a baseline.
2. **Protect state.** Check whether renames, defaults, or dependency changes could replace resources, widen access, or interrupt readers. Preserve stable identities and data. If a migration is needed, add the new path, verify it, migrate consumers, and only then retire the old path. Describe how to roll back before cutover.
3. **Make the smallest scoped edit.** Follow the project's conventions. For [Ansible](../../ansible-ops/SKILL.md), check task ordering and handlers. For any automation, check [idempotency](../references/principles/make-operations-idempotent.md) and recovery after a partial run.
4. **Verify what you can locally.** Follow [Prove It Works](../references/principles/prove-it-works.md). Use the project's existing syntax checks, fixtures, policy tests, and rendered plan or saved artifact diff. Inspect replacements, deletions, and security changes. Use an isolated emulator when available and appropriate. A missing secret, tool, or baseline blocks only the dependent check.
5. **Keep execution separate.** Never turn a blocked check into a live lookup or deployment. Before any separately authorized operation, verify the target and show the exact scope, effect, and rollback. Check the result only through permitted observations.

**Reply:** what changed, affected consumers and state, checks and their limits, remaining risks, and rollback. Prepare a [PR](open-pr.md) when requested.
