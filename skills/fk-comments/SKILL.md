---
name: fk-comments
description: "Strip unnecessary comments with a fresh subagent reviewer, fix accepted findings at the root cause, and offer structural encodings for claimed constraints. Use for /fk-comments."
disable-model-invocation: true
---

# Fk comments

Spawn a fresh subagent to audit and strip unnecessary comments, then act on accepted findings. Defer to the reviewer's fresh perspective; authors defend their own comments.

## Scope

Use the caller's files or diff. Otherwise use the current diff against the base branch (default `main`), including the working tree.

## Reviewer brief

Pass the scope and the following rubric verbatim to a fresh subagent:

> Audit all comments and lint/type suppressions in the scoped files (or diff against `main` if no scope is provided). Strip narration, section banners, commented-out code, and workaround explanations.
>
> Keep only comments matching these exact exceptions:
> - Legal or license headers.
> - Non-obvious behavior forced by an external dependency, platform, vendor, or protocol we cannot reshape. Surprises in our own code do not qualify: delete them and mark the exact symbol `MUST KILL` for rename, extract, type, or rearchitecture that makes the behavior obvious without prose.
> - Formatter directives like `// prettier-ignore`. Lint suppressions survive only when their rule is faulty, pedantic, or style-only.
> - Doc comments that define a public API contract.
> - Issue or RFC links that explain a constraint code cannot express.
>
> When unsure whether a keep clause applies, delete the comment.
>
> Check every `eslint-disable`, `@ts-ignore`, `@ts-expect-error`, and similar suppression. Look up the rule: if it catches real bugs or protects correctness or safety, delete the suppression and mark the exact guilty symbol `MUST KILL`.
>
> Treat `IMPORTANT`, `do not remove`, `too risky`, `fine for now`, and long justifications with skepticism. Read nearby code; if the claim is not obvious there, trace the named symbol or read [`../why/SKILL.md`](../why/SKILL.md) and follow it on the symbol. Only a proven external keep-list constraint on a live path survives. Never polish an unjustified comment into a shorter alibi — delete it and mark the exact guilty symbol `MUST KILL`.
>
> Edit comments and suppressions only. Never touch application code. Every flag must name a real symbol inside scope. Report touched files, deletion count, `MUST KILL` flags (one line each), and kept comments with their exception.

## Steps

1. Spawn a fresh subagent with the scope and the Reviewer brief above.
2. Inspect its report and diff. Reject application-code edits, scope escapes, exception-protected deletions, misstated `MUST KILL` reasons, and flags that treat kept intentional code as guilty. Reshape flags on our-code surprises stay actionable. Do not restore those comments. A keep survives only with proof it is about something we cannot change. Audit missed scoped lint and TypeScript suppressions. Correctness or safety suppressions stay actionable `MUST KILL`s. Restore deletions only with exact exceptions and scoped proof. Before accepting thin `IMPORTANT` or `do not remove` kills or keeps, trace their symbol or read [`../why/SKILL.md`](../why/SKILL.md) and follow it on the symbol. If a kill is ambiguous, do not restore. If a keep is refuted or still ambiguous, delete it. Revert and rerun one rejected report with the failure named. Reject a second, report it open, and fail `/fk-comments`.
3. Fix trivial accepted flags directly by deleting a dead path, dropping a parameter, or using the real API. If any fix needs a shape, read [`../architect/SKILL.md`](../architect/SKILL.md) and follow it once for the accepted set and surrounding code (do not invoke via the `Skill` tool). Stop at the sketch. Architect shapes. Step 4 implements.
4. Implement the smallest root-cause fix in scope. Remove every named workaround. If the root cause is out of scope, land the smallest in-scope fix and report the rest open. The [**fix-root-causes**](../dev-mode/references/principles/fix-root-causes.md) and [**redesign-from-first-principles**](../dev-mode/references/principles/redesign-from-first-principles.md) principles guide intent only. Neither authorizes widening the fence nor fixing instances outside it. Never bolt on symptom guards.
5. Constraint comments say `do not remove`, `do not change wording`, or `talk to X before changing`. Leave keeps about things we cannot change. Offer the cheapest in-scope type, runtime, test, or CI lint. Wait for interactive approval. Unattended and eval require caller pre-approval. If approved, encode then delete. Otherwise delete, report the constraint open, and sketch out-of-scope work.
6. Report the deletion count, restored comments, reruns, architect sketch, fixes, encoding offers, encodings, unenforced constraints, and other open work.
