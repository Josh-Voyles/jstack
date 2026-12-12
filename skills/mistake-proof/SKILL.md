---
name: mistake-proof
description: "Eliminate recurring agent mistakes via architecture, types, lints, tests, and docs last. Use for /mistake-proof."
disable-model-invocation: true
---

# Mistake proof

The operator keeps correcting agents in this repo for the same mistakes. Change the repo so the next agent can't make them.

Assume every contributor is an agent that sees only the files it opened, copies the nearest example, and takes the shortest path that compiles. Design the repo so a change that looks right from one file is right for the whole repo.

## Find the mistake classes

First, read recent commits, reverts, review comments, agent instruction files, and comments that explain workarounds. Group the mistakes into classes. A class counts once it has happened twice.

## Fix each class at the highest level that works

1. **Eliminate it with architecture.** Give each piece of state one owner and each task one supported way. Hide internals so the wrong import fails. Replace hand-synced lists with one source of truth. Delete old ways and dead code an agent would copy.
2. **Enforce it with types so the bad state can't be written.** If bad code still compiles, add a lint or CI check whose error names the file, type, or function to use instead. If the pattern is already common, fail only when a change adds more.
3. **Test the behavior.** Fix or delete any test that still passes when the behavior it checks breaks, or that fails when only the internals change.
4. **Write docs or agent rules last, only for judgment calls.** Nothing fails when an agent skips them.

## Fix and prove

Then fix the most frequent classes now, one commit each. Prove each new check fails on a real past mistake. Run the same command locally and in CI. Exceptions go on the offending line with a reason, an expiry date, and a human's approval.

## Encode, then delete the prose

Once a type, architecture boundary, lint, or test blocks the mistake class, drop the rule from agent instruction files instead of keeping a duplicate enforcement table. Let the failing check's error message own the rule and name the replacement. Keep agent instruction prose only for unenforced judgment calls. If the operator corrects an unenforced rule a second time, fix it at the highest level in the same change and delete the prose rule.

**Reply:** each class with its evidence, the level you picked, and why a higher level didn't work.
