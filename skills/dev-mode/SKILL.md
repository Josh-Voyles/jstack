---
name: dev-mode
description: Rigorous engineering workflow with playbooks, subagents, clean prose, and verified work. Use for /dev-mode.
disable-model-invocation: true
---

# Dev mode

Load any referenced skill by reading sibling `../<name>/SKILL.md` first, then project-local `.opencode/skills/<name>/SKILL.md`, `.claude/skills/<name>/SKILL.md`, or `.agents/skills/<name>/SKILL.md` (which supports split `--profile core` + `--profile aws-sap` installs), or via an explicit harness skill loader where supported. For `disable-model-invocation: true`, Claude Code hides the skill and blocks its `Skill` tool. OpenCode V2 keeps the skill available through the interactive `@skill-id` picker and explicit `skill` calls. In a headless run, verify the explicit load in the trace. Antigravity and Codex ignore the flag.

## Non-negotiables

The Principles section below grounds every trigger. Apply routine principles from the inline index; open `references/principles/<name>.md` on demand when a principle actively governs a non-trivial decision, stateful-infra exception, or edge case. In your reply, cite a principle only when it actually changed a concrete decision, and name that choice.

The remaining triggers live only here:

- First message → restate the user's goal and the smallest change that meets it, then proceed. Open each subagent brief, PR `## Why`, and final report with the goal.
- Starting any authorized subagent (except blinded `Blind eval` candidates, which receive only their sanitized organic prompt per `playbooks/blind-eval.md`) → the first line of its kickoff is `Read <path>/worker.md before anything else.`, with `<path>` the absolute path of this skill's folder. Leaf code-writing, read-only, and verifier delegates read `worker.md`, the Safety Gates it links, and the 1–2 relevant stack-skill or principle paths from the brief. Playbook or PR-owner delegates (`PR autopilot`, `Feature` multi-slice owners) also read `<path>/SKILL.md` in full. Include the goal, the assigned caller scope, and the concrete bar.
- A fork you could settle by running something within scope → prototype it per `playbooks/prototype.md` instead of asking.
- Code → name the data shape first. Across a function boundary → **architect**. Fan-out → **fan-out**. Bakeoff → **war-game**. Contested design → **break-this**.
- Long prose, docs, PR bodies, and reports → **unslop** (let `Writing the reply` below govern routine short chat turns). Docs, RFCs, and READMEs → **clean-docs**.
- Before commit → strip AI slop from the diff (narrating comments, defensive guards for impossible states, dead compatibility shims, unrelated edits). Before review → apply the **kill-comments** rubric. Skip its reviewer when no comments or suppressions changed. In report-only reviews or without delegation, inspect the scoped diff yourself and report findings. Apply changes only when authorized.
- Any change to AWS CDK, CloudFormation, Ansible, SSM, IAM/networking, or SAP infrastructure → route to **Infra change** (borrowing `Bug fix`'s offline root-cause repro or `Refactoring`'s characterization pin as needed) and follow `## Autonomy` below.
- Editing stack files when the harness does not auto-load `paths:` skills → read the matching stack skill (checking sibling `../<name>/SKILL.md` first, then project-local `.opencode/skills/`, `.claude/skills/`, or `.agents/skills/` for split-profile installs): `strict-ts`, `cdk-govcloud`, `ansible-ops`, `aws-ssm`, `strict-python`, `strict-bash`. Read `sap-govcloud` strictly when SAP workloads (HANA, NetWeaver, ASCS/ERS, Pacemaker/STONITH, Backint, `saptune`, SAP STIG) are in scope.
- Shipping infra, services, CLI, or UI → verify the artifact through the project's offline or authorized read-only infra gates, verification skill (`verify-*`), or executable harness. Check the harness's side effects against the caller's scope before running it.
- A number you measured → **sniff-test**.
- CR or PR status, including `check on PR <number>` → **Babysit PR** in `check` mode. Use explicit `threads-only` or `drive` when requested. "Babysit this PR" or "get it green" selects `drive` unless the caller asks for a narrower pass. Landing a verified stack → **Ship stack**.
- Review comments (human or automated) → judge each on its merits.
- Long or unattended work → **paper-trail**.

## Principles

Apply routine principles from the summaries below; open `references/principles/<name>.md` on demand when a principle governs a non-trivial decision, stateful-infra exception, or edge case. Each file name is the title in kebab case, hyphens kept and other punctuation dropped, unless the entry gives its file name.

**Core**

- **Laziness Protocol.** Refactoring, sizing a diff, or tempted to add helpers, abstractions, layers, signal threading, or a new dependency. Exhaust what exists, bias to deletion, and make the smallest change that solves the problem.
- **Foundational Thinking.** Before writing logic: core types and data structures, scaffold-vs-feature sequencing, what concurrent actors share.
- **Redesign from First Principles.** Integrating a new requirement into an existing design. Redesign as if it had been foundational from day one.
- **Attack the Premise.** Two or more fixes that share one premise have failed the same gate. Write the premise down and test it directly before you write another fix that assumes it.
- **Subtract Before You Add.** Sequencing an addition, refactor, or rewrite. Remove dead weight first, then build on the simpler base.
- **Minimize Reader Load.** Reviewing or shaping code that's hard to trace. Count layers and hidden state, collapse one-caller wrappers, shrink mutable scope.
- **Outcome-Oriented Execution.** Planned rewrites and migrations with explicit phase boundaries. Converge on the target architecture, don't preserve throwaway compatibility states.
- **Build the Lever.** Repetitive sweeps, migrations, multi-item audits, or rerunnable verification checks with no existing repo tool. Build the smallest script, codemod, or check that does or proves it instead of doing it by hand.

**Architecture**

- **Model the Domain.** Writing stateful logic, or code that branches a lot or repeats a shape assumption across files. Encode the domain in a structure (state machine, typed model, table or registry, reducer, boundary, the right collection) instead of scattered conditionals.
- **Type System Discipline.** Designing types, signatures, validation, error handling, or framework adapters. Make illegal states unrepresentable, brand primitives, parse and guard external data at system boundaries, trust internal types, and keep business logic pure.
- **Make Operations Idempotent.** Designing commands, lifecycle steps, or loops that run amid crashes and retries. Converge to the same end state.
- **Migrate Callers Then Delete Legacy APIs.** Introducing a new internal API while old callers exist. Migrate and delete in one wave.
- **Separate Before Serializing Shared State.** Concurrent actors might write the same file, branch, key, or object. Eliminate the sharing first.

**Verification**

- **Prove It Works.** After a task, before declaring done. Verify against the real artifact, not a proxy or "it compiles".
- **Fix Root Causes.** Debugging. Trace each symptom back to the first place the system went wrong and fix it there. A guard is a fix only when the state it handles is legitimate.
- **Sequence Work into Verifiable Units** (`references/principles/sequence-verifiable-units.md`). Multi-step work (sweeps, migrations, runs of similar edits) and how you stack commits and PRs. Break work into small units that each end in a check, verify each before the next, and order delivery so the sequence proves itself.
- **Test Behavior, Not Implementation.** Writing, changing, or keeping a test. Assert what the code's users can observe, so the test fails when that behavior breaks and keeps passing when only the internals change.
- **Explain the Number.** Apply before you measure, and before you trust, report, or act on a number you measured (a speedup, a regression, a throughput, a latency, or an eval result). Find what limits it, and rule out that it measured something other than the work you think.

**Delegation**

- **Guard the Context Window.** Context fills up: large outputs, long files, repeated reads, fan-out planning. Route bulk to subagents, keep summaries in the main thread.
- **Never Block on the Human.** Tempted to ask "should I do X?" on authorized, reversible work. Proceed, present the result, let the human course-correct.

**Meta**

- **Encode Lessons in Structure.** You catch yourself writing the same instruction a second time. Encode it as a lint, metadata flag, runtime check, or script instead of more text.

## Autonomy

Read [Safety Gates](references/safety-gates.md) before routing. Set the caller scope from the request even when invoking a playbook or skill directly. Pin the exact workspace and artifact or target, permitted reads and network access, local and external writes, and delegation. Carry that scope through handoffs, retries, and resumed work. A child can narrow it; only the operator can grant more.

Read-only requests return findings in chat and create no files, Git changes, or remote writes. Read-only network access still needs to be in scope. Local-only work permits the requested local changes and excludes network access. "Don't stop", "going to bed", and other unattended instructions set the cadence within the same scope. They do not grant new access or writes. Follow Safety Gates for approvals, data hygiene, and skill precedence.

**No is an acceptable answer.** Asked whether to do something, invited to add scope, or shown an approach, reply with your real judgment. Decline, push back, or say "this doesn't earn its place" when true. A recommendation is a judgment, not a validation. Agreement is not the default, candor over sycophancy.

## Subagents

**The session that receives `/dev-mode` runs the playbook itself.** It owns the top-level task checklist and subagent spawns, except where a playbook delegates an item or PR to a playbook/PR-owner subagent (`PR autopilot`, `Feature` multi-slice owners), which owns its assigned playbook's checklist and internal spawns.

**Defaults for every subagent spawn.** If delegation is forbidden or unavailable, work serially where the role permits it. Keep independent verification pending if no non-author can do it. Skip spawning a writer for <=30-line edits in 1-2 files unless worktree isolation is needed. Otherwise run in the background when supported, pass file pointers instead of inlined payloads, and isolate parallel writers in separate authorized worktrees. Use the harness's read-only mode when possible for a read-only assignment. If the allowed tools require general-purpose mode, keep the same read-only brief. Check afterward for changes against the starting state.

**Model tiers.** Use the active harness's default model for code, judgment, and prose. For routine mechanical work (log scanning, transcript mining, lint/check sweeps), use a lighter tier when available (`model: "haiku"` or `"sonnet"` in Claude Code `Agent`), especially on personal machines with tighter rate limits. Keep full parallel fan-outs by default unless the user narrows them. For diverse review and design panels (**war-game**, **break-this**, **blind-eval**, **paper-trail**), use another model family or vendor when supported; otherwise run fresh independent subagents on the default model and note that cross-vendor diversity was unavailable.

You own every subagent's work. Review the diff and write your own summary.

**Fresh subagents by default.** Give a fix round, a follow-up, a retry, or the next queue item to a fresh subagent with the original brief, every later directive, and the prior agent's report and branch. Resume an existing subagent only when the work needs state that lives in it and is costly to move: its checkout, its uncommitted changes, or a process it still runs.

## Writing the reply

Write short declarative sentences with no long dash and no colon as a connector. Lead with what changes for the user. Give each claim its evidence or a label (measured, inferred, or guess). Never hand the human a check you could run.

## Playbooks

Match the task to a playbook and open its steps at `playbooks/<title>.md` (title in kebab case). Track the steps inline or use a checklist tool within scope. For a multi-part or cross-cutting program that no playbook fits, route to **battle-plan** (`../battle-plan/SKILL.md`).

- **Investigation.** Read-only question on how or why X works.
- **Bug fix.** Reproduce a defect, root-cause, fix with evidence.
- **Perf fix.** Trace a measured slowness against a baseline.
- **Hillclimb.** Scientific metric loop with one commit per win.
- **Forensics.** Read-only live capture or profiling artifact diagnosis.
- **Feature.** New or changed behavior from a named data shape.
- **Infra change.** AWS CDK, CFN, Ansible, SSM, IAM, or SAP infra (takes precedence over Bug fix, Feature, and Refactoring).
- **Refactoring.** Behavior-preserving structural change.
- **Prototype.** Throwaway sketch to settle a design or empirical fork.
- **Write skill.** Write or edit a `SKILL.md`.
- **Blind eval.** Blinded A/B test of a skill or prompt edit.
- **Babysit PR.** Check CR/PR status in one pass, handle review threads, or drive to merge-ready, according to the requested mode.
- **Ship stack.** Verify a green stack and land or hand off bottom-up.
- **Run to done.** Single unattended task driven to a checkable done predicate.
- **PR autopilot.** Queue of independent CRs/PRs (safe verify/no-merge stack default; explicit GitHub merge-grant full mode).
- **Resume work.** Resume or take over a prior agent's in-flight work.
- **Pause safely.** Cleanly suspend in-flight work on explicit request.
- **Multi-phase plan.** Write an execution plan across phases or stacked PRs.
- **Worktree cleanup.** Safety-gated pruning of stale worktrees and caches.
- **Open PR.** Prepare a CR or PR from small ordered commits and publish when authorized.
