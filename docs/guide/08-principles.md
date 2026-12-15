# Steer with principle names

You can steer a task mid-run by naming one of the 24 principles in [`/dev-mode`](../../skills/dev-mode/SKILL.md#principles). Each name links to a short reference. The agent should mention a principle in its reply only when it changed a decision.

## Steering in practice

Say the agent is about to add a plugin layer and wildcard permissions for a single-format command:

```text
apply minimal viable product and least privilege. build only the csv export and scope the token read-only to one path.
```

Say the agent is about to bolt a new adapter onto three existing ones:

```text
use subtract before you add. delete the obsolete adapters first, then design what's left.
```

Say it claims success because the build passed:

```text
apply prove it works. run the real import flow and show me the written records.
```

Say two parallel attempts are about to write to the same branch:

```text
separate before serializing shared state. give each attempt its own worktree, no locks.
```

## Core

- [Minimal Viable Product](../../skills/dev-mode/references/principles/minimal-viable-product.md): cut scope to the smallest working slice, defer speculative capabilities and abstractions, and keep security posture minimal.
- [Laziness Protocol](../../skills/dev-mode/references/principles/laziness-protocol.md): reuse what works and make the smallest complete change, including affected callers.
- [Experience First](../../skills/dev-mode/references/principles/experience-first.md): walk through the user's task, including recovery from a mistake, before choosing a design.
- [Foundational Thinking](../../skills/dev-mode/references/principles/foundational-thinking.md): choose the data structures and decide who owns them before writing the logic.
- [Redesign from First Principles](../../skills/dev-mode/references/principles/redesign-from-first-principles.md): ask what the design would look like if the new requirement had been there from day one.
- [Attack the Premise](../../skills/dev-mode/references/principles/attack-the-premise.md): when two fixes fail the same way, test the assumption they share.
- [Subtract Before You Add](../../skills/dev-mode/references/principles/subtract-before-you-add.md): remove obsolete paths first, once you've checked nothing still relies on them.
- [Minimize Reader Load](../../skills/dev-mode/references/principles/minimize-reader-load.md): cut unnecessary layers and keep mutable state close to where it changes.
- [Outcome-Oriented Execution](../../skills/dev-mode/references/principles/outcome-oriented-execution.md): plan a migration around the intended end state and retire temporary compatibility code when safe.
- [Build the Lever](../../skills/dev-mode/references/principles/build-the-lever.md): when a manual check keeps recurring, turn it into a small command anyone can rerun.

## Architecture

- [Model the Domain](../../skills/dev-mode/references/principles/model-the-domain.md): represent recurring rules in one model so callers agree on which states are valid.
- [Type System Discipline](../../skills/dev-mode/references/principles/type-system-discipline.md): validate external inputs at the boundary and use types the rest of the program can trust.
- [Least Privilege](../../skills/dev-mode/references/principles/least-privilege.md): grant only the exact permissions, accounts, credentials, and network reachability the required behavior needs.
- [Make Operations Idempotent](../../skills/dev-mode/references/principles/make-operations-idempotent.md): a retry after a partial failure should reach the same result as a clean run.
- [Migrate Callers Then Delete Legacy APIs](../../skills/dev-mode/references/principles/migrate-callers-then-delete-legacy-apis.md): move internal callers together. Use a phased cutover for external consumers or persistent data.
- [Separate Before Serializing Shared State](../../skills/dev-mode/references/principles/separate-before-serializing-shared-state.md): try giving writers separate files, keys, or worktrees before adding a lock.

## Verification

- [Prove It Works](../../skills/dev-mode/references/principles/prove-it-works.md): match the claim to the strongest available evidence and say which checks were blocked.
- [Fix Root Causes](../../skills/dev-mode/references/principles/fix-root-causes.md): trace the symptom to the first point where the system went wrong.
- [Sequence Work into Verifiable Units](../../skills/dev-mode/references/principles/sequence-verifiable-units.md): check each change before building the next one on top of it.
- [Test Behavior, Not Implementation](../../skills/dev-mode/references/principles/test-behavior-not-implementation.md): assert something a user or caller can observe so the test survives a refactor.
- [Explain the Number](../../skills/dev-mode/references/principles/explain-the-number.md): identify the bottleneck and check that the measured run did the expected work. Use [`/sniff-test`](../../skills/sniff-test/SKILL.md) for performance claims.

## Delegation

- [Guard the Context Window](../../skills/dev-mode/references/principles/guard-the-context-window.md): keep findings and source pointers in the main conversation. Delegate bulk reading when permitted.
- [Never Block on the Human](../../skills/dev-mode/references/principles/never-block-on-the-human.md): continue authorized, reversible work while a separate decision is pending.

## Meta

- [Encode Lessons in Structure](../../skills/dev-mode/references/principles/encode-lessons-in-structure.md): replace repeated advice with a type, lint, or regression check. [`/mistake-proof`](../../skills/mistake-proof/SKILL.md) helps find recurring mistakes.

Next: [Make it yours](./09-make-it-yours.md).
