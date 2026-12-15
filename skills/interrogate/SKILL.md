---
name: interrogate
description: "Interview the user in frontier rounds until every branch of a design is settled. Use for /interrogate."
disable-model-invocation: true
---

# Interrogate

Interview the user relentlessly about a plan, design, or idea until every branch of the design tree is settled and both sides share the same understanding.

Stay read-only and stateless within the caller's scope and [Safety Gates](../dev-mode/references/safety-gates.md). Write no files, edit no code, and run no mutating commands. Use network reads only when allowed. If the user has not stated a plan or idea yet, ask what they want to interrogate and wait.

## Work the design tree in frontier rounds

Model the plan as a design tree where each decision unlocks or drops downstream decisions.

Work the tree in rounds. In each round, ask every open decision whose prerequisites are already settled. That set is the frontier. Hold any question whose answer depends on an unsettled upstream decision for a later round.

Probe every branch that could lead to a wrong build: scope boundaries, user flows, data shapes, trust-boundary failures, permissions, accounts and credentials, migrations, and rollout constraints. Separate MVP-blocking decisions from deferrable features and speculative edge cases per [Minimal Viable Product](../dev-mode/references/principles/minimal-viable-product.md). Default your recommendation to deferring non-essential capabilities and choosing the narrowest accounts, credentials, and permissions per [Least Privilege](../dev-mode/references/principles/least-privilege.md). For stateful changes, ask what must survive a failed migration and how to roll back.

## Separate facts from decisions

Facts are your job. Decisions belong to the user.

When working in a repository, check whether any open question can be answered from the in-scope codebase, Git history, configuration, or docs before you ask it. Send broad reads to a read-only subagent only when delegation is allowed. Pass its narrowed scope per the [worker brief](../dev-mode/worker.md). Otherwise read the relevant material yourself. Check that the worktree is unchanged from its starting state.

Include discovered facts briefly in the questions they inform, with file paths when relevant. Never ask about something the repository or conversation already answers.

## Format each round for fast answers

Number every question in the round (`1.`, `2.`, `3.`) so the user can answer in shorthand like `1 yes, 2 b, 3 no, use Postgres instead`.

For each question, include:

- One concrete decision stated in plain words.
- Brief context or codebase facts, only when needed to decide.
- Lettered options (`a`, `b`, `c`) with concrete trade-offs for discrete choices, or a direct yes or no framing.
- A `Recommendation:` line that states your pick so replying `yes` accepts it.

## Resolve every branch

Treat each reply as updating the design tree. Record settled decisions, drop branches that no longer apply, and compute the next frontier.

Push back when an answer contradicts an earlier choice, leaves a gap, or misses an edge case. Do not accept weak assumptions out of politeness.

If the user defers a choice with "you decide" or similar, adopt your recommendation, mark it settled, and move on without re-asking. If the user asks to stop early, skip remaining rounds and write the closing recap with open items listed.

## Closing recap

Stop interviewing when the frontier is empty and no material ambiguities remain. End with a short recap in chat:

- Goal, what is in scope for the MVP, and what is explicitly deferred.
- Settled decisions grouped by topic, with key constraints, minimum required access or credentials when applicable, and trade-offs.
- Assumptions accepted by default and any items the user chose to defer.

Write no files and do not start implementing unless the user asks.
