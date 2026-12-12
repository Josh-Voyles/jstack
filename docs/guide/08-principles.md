# Steer with principle names

This skill pack bundles 21 principles as reference docs under [`skills/dev-mode/references/principles/`](../../skills/dev-mode/references/principles/). `/dev-mode` indexes all 21 inline, opens a principle's reference file on demand for non-trivial decisions, stateful-infra exceptions, or edge cases, and cites a principle in its reply only when it actually changed a concrete decision.

You don't invoke principles. You use their names to steer. Each name points at a specific rule, so one phrase redirects the work more precisely than a paragraph of instructions.

## Steering in practice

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

Each phrase lands because the rule behind it is specific. The agent must name which concrete choice the rule changed. A principle citation with no decision behind it means the agent named the rule without applying it.

## How the 21 are grouped

The canonical one-line index of all 21 principles lives in [`dev-mode/SKILL.md`](../../skills/dev-mode/SKILL.md#principles), with detailed rules, litmus tests, and stateful-infra exceptions in [`skills/dev-mode/references/principles/`](../../skills/dev-mode/references/principles/):

- **Core (8):** sizing diffs, choosing data structures, first-principles redesign, deleting before adding, testing premises, and building rerunnable levers (`Laziness Protocol`, `Foundational Thinking`, `Redesign from First Principles`, `Attack the Premise`, `Subtract Before You Add`, `Minimize Reader Load`, `Outcome-Oriented Execution`, `Build the Lever`). For stateful cloud or SAP resources, `Redesign from First Principles`, `Subtract Before You Add`, and `Outcome-Oriented Execution` enforce expand-then-contract with `RemovalPolicy.RETAIN` or phased cutover and a verified rollback path instead of destructive replacement or live breakage.
- **Architecture (5):** state modeling, type discipline with boundary guards and pure internal business logic, idempotency, one-wave migrations (with stateful cloud/SAP expand-then-contract exceptions), and eliminating shared mutable state (`Model the Domain`, `Type System Discipline`, `Make Operations Idempotent`, `Migrate Callers Then Delete Legacy APIs`, `Separate Before Serializing Shared State`).
- **Verification (5):** real-artifact proof, root-cause fixes, verifiable commit units, behavior-focused tests, and vetting measurements via [`/sniff-test`](../../skills/sniff-test/SKILL.md) (`Prove It Works`, `Fix Root Causes`, `Sequence Work into Verifiable Units`, `Test Behavior, Not Implementation`, `Explain the Number`).
- **Delegation (2):** subagent context hygiene and staying unblocked on reversible work (`Guard the Context Window`, `Never Block on the Human`).
- **Meta (1):** encoding repeated lessons as lints, types, checks, or scripts via [`/mistake-proof`](../../skills/mistake-proof/SKILL.md) (`Encode Lessons in Structure`).

Don't memorize the list. Skim the index in `dev-mode/SKILL.md`, then come back when you catch an agent doing something a name here would have prevented.

Next: [Make it yours](./09-make-it-yours.md).
