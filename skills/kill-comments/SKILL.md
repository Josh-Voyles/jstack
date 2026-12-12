---
name: kill-comments
description: "Strip unnecessary comments via a fresh reviewer and fix root causes. Use for /kill-comments."
disable-model-invocation: true
---

# Kill comments

Use a fresh reviewer when delegation is in scope; authors defend their own comments. Follow [Scope](../dev-mode/references/safety-gates.md#scope). When edits are out of scope, apply the rubric as read-only findings and return proposed deletions and fixes without applying them. If delegation is out of scope, review serially and label the result as such.

## Scope

Use the caller's files or diff. Otherwise use the current diff against the base branch, including the working tree. Skip spawning the reviewer subagent if the diff adds or modifies zero comments, zero lint/type/tool suppressions, and zero compliance suppressions (`NagSuppressions.addResourceSuppressions`, CloudFormation `Metadata.cfn_nag`, `checkov:skip`).

## Reviewer brief

Before spawning the reviewer, prepend `Read <abs-skills-dir>/dev-mode/worker.md before anything else.` and substitute real absolute paths for `<abs-skills-dir>` (never pass bare relative `../why/SKILL.md` verbatim into a repo-cwd subagent). Pass the scope and the following rubric verbatim after path substitution:

> Audit all comments and lint/type/compliance suppressions in the scoped files (or diff against the base branch if no scope is provided). Strip narration, section banners, commented-out code, and workaround explanations.
>
> Keep only comments matching these exact exceptions:
> - Legal or license headers.
> - Non-obvious behavior forced by an external dependency, platform, vendor, or protocol we cannot reshape. Surprises in our own code do not qualify: delete them and mark the exact symbol `MUST KILL` for rename, extract, type, or rearchitecture that makes the behavior obvious without prose.
> - Formatter directives (`// prettier-ignore`, `# fmt: off`).
> - Justified stack-skill suppressions that carry an accurate inline reason for an external or target-host constraint (such as `# shellcheck disable=SC1091 # ...` for target-host SAP profiles, Bandit `# nosec`, or Ansible `# noqa` on SAP binaries), plus documented compliance suppressions (`NagSuppressions.addResourceSuppressions`, CloudFormation `Metadata.cfn_nag`, `checkov:skip`) that accurately match the resource. Other lint suppressions survive only when their rule is faulty, pedantic, or style-only.
> - SAP Note citations (`# SAP Note 2292690`), DISA STIG / FedRAMP / ATO / POAM exception comments, and issue or RFC links that explain a constraint code cannot express.
> - Doc comments that define a public API contract.
>
> When unsure whether a keep clause applies, delete the comment.
>
> Check every comment suppression (`eslint-disable`, `@ts-ignore`, `@ts-expect-error`, Python `# noqa` / `# type: ignore` / `# nosec`, Bash `# shellcheck disable=`, Ansible `# noqa:`) and every compliance suppression (`NagSuppressions.addResourceSuppressions`, CloudFormation `Metadata.cfn_nag`, `checkov:skip`). Look up the rule and verify compliance comments skeptically against the actual code or resource config: if a comment lies (such as claiming an internal CIDR on a `0.0.0.0/0` rule) or a suppression hides a real bug, correctness issue, or safety gap, mark the exact guilty symbol `MUST KILL`. Delete unjustified comment-only suppressions inline. Treat executable or structured compliance suppressions (`NagSuppressions.addResourceSuppressions`, CloudFormation `Metadata.cfn_nag`, `checkov:skip`) as flag-only (`MUST KILL` if unjustified); never delete executable code, imports, or template metadata in this pass.
>
> Treat `IMPORTANT`, `do not remove`, `too risky`, `fine for now`, and long justifications with skepticism. Read nearby code; if the claim is not obvious there, trace the named symbol or read `<abs-skills-dir>/why/SKILL.md` directly (required on Claude Code) and follow it on the symbol. Only a proven external keep-list constraint on a live path survives. Never polish an unjustified comment into a shorter alibi; delete it and mark the exact guilty symbol `MUST KILL`.
>
> Edit comments and comment-only suppressions only. Never touch application code, imports, or executable/structured compliance suppressions (flag unjustified ones as `MUST KILL` for Step 4). Every flag must name a real symbol inside scope. Report touched files, deletion count, `MUST KILL` flags (one line each), and kept comments with their exception.

## Steps

1. Confirm the skip check in Scope. For a report-only review, treat edits in the rubric as proposals and stop after reporting them. For authorized reviewer edits, establish a clean rollback boundary: use an authorized isolated git worktree with the scoped files copied into it, or an existing checkpoint covering those files. When delegation is authorized, pass the scope and Reviewer brief to a fresh subagent with `<abs-skills-dir>/dev-mode/worker.md` prepended and absolute paths resolved.
2. Inspect its report and diff. Reject application-code edits, edits to executable/structured compliance suppressions or imports, scope escapes, exception-protected deletions, misstated `MUST KILL` reasons, and flags that treat kept intentional code as guilty. Reshape flags on our-code surprises stay actionable; do not restore those comments. A keep survives only with proof it describes an external constraint we cannot change (and matches the actual code/config). Audit missed scoped lint, TypeScript, Python, Bash, Ansible, and compliance (`NagSuppressions.addResourceSuppressions`, `Metadata.cfn_nag`, `checkov:skip`) suppressions. Correctness or safety suppressions and lying compliance comments stay actionable `MUST KILL`s. Restore deletions only with exact exceptions and scoped proof. Before accepting thin `IMPORTANT` or `do not remove` kills or keeps, trace their symbol or read [`../why/SKILL.md`](../why/SKILL.md) directly (required on Claude Code) and follow it on the symbol. If a kill is ambiguous, do not restore. If a keep is refuted or still ambiguous, delete it. To reject a report, discard the isolated worktree (or restore strictly to the pre-review checkpoint, never clobbering uncheckpointed user edits) and rerun once with the failure named. Reject a second, report it open, and fail `/kill-comments`. When accepting an isolated-worktree run, apply only the verified comment diff back to the main tree and remove the temporary worktree.
3. Fix trivial accepted flags directly by deleting a dead path, dropping a parameter, or using the real API. If any fix needs a shape, read [`../architect/SKILL.md`](../architect/SKILL.md) directly (required on Claude Code) and follow it once for the accepted set and surrounding code. Stop at the sketch. Architect shapes. Step 4 implements.
4. Implement the smallest root-cause fix in scope, including removing flagged executable or structured compliance suppressions (`NagSuppressions.addResourceSuppressions`, CloudFormation `Metadata.cfn_nag`, `checkov:skip`) cleanly alongside underlying resource fixes and unused imports. Remove every named workaround. If the root cause is out of scope, land the smallest in-scope fix and report the rest open. The [**fix-root-causes**](../dev-mode/references/principles/fix-root-causes.md) and [**redesign-from-first-principles**](../dev-mode/references/principles/redesign-from-first-principles.md) principles guide intent only. Neither authorizes widening the fence nor fixing instances outside it. Never bolt on symptom guards.
5. Constraint comments say `do not remove`, `do not change wording`, or `talk to X before changing`. Leave keeps about things we cannot change. Offer the cheapest in-scope type, runtime, test, or CI lint. Wait for interactive approval. Unattended and eval require caller pre-approval. If approved, encode then delete. Otherwise delete, report the constraint open, and sketch out-of-scope work.
6. Report the deletion count, restored comments, reruns, architect sketch, fixes, encoding offers, encodings, unenforced constraints, and other open work.
