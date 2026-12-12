---
name: battle-plan
description: "Design an auditable playbook when no narrower playbook fits a large program. Use for /battle-plan."
disable-model-invocation: true
---

# Battle plan

When the task matches no playbook, design one. The deliverable before any code is the workflow itself: a sequence of phases that scales rigor to the task, runs the scientific method, and leaves a decision trail a human can audit after stepping away.

## Start

Open a task checklist (or track inline if no checklist tool is available) whose first item is to read the Principles section of [`../dev-mode/SKILL.md`](../dev-mode/SKILL.md) and [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md). Load any sibling skill referenced below by reading `../<name>/SKILL.md` directly rather than calling the `Skill` tool. Then add the phases below as checklist items.

## Phase A: Frame (Plan approval boundary)

Ground first, then commit. Don't start execution until you can state:

- The definition of done as a falsifiable predicate (the [**prove-it-works**](../dev-mode/references/principles/prove-it-works.md) principle).
- Scope, quantified: rough units and effort, plus the blockers grounding surfaced.
- The rigor level, biased high. One-way doors and high blast radius get more. Reversible low-stakes steps get less. Rigor is gates and artifacts, not "try harder".
- A concise phase outline and key tradeoffs.

**Human approval boundary:** Present this Phase A plan and pause for operator approval before starting a multi-hour run or any gated action. Two cases skip the Phase A pause and move directly into Phase B:
- Small, local reversible runs (the [**never-block-on-the-human**](../dev-mode/references/principles/never-block-on-the-human.md) principle).
- Runs where the user already gave an unattended/"don't stop" directive with a checkable done predicate on local reversible work, which proceed immediately using [`../dev-mode/playbooks/run-to-done.md`](../dev-mode/playbooks/run-to-done.md)'s loop while keeping all **Always pause** gates in [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md) intact.

## Phase B: Design the workflow and start execution

Once Phase A clears approval (or qualifies under the reversible/unattended rules above), decompose the approved plan into atomic, independently-landable units and begin execution. Sequence riskiest-unknown-first. Scaffold and verification come before features (the [**foundational-thinking**](../dev-mode/references/principles/foundational-thinking.md) principle).

- Build the verification harness before the work, with the baseline captured from the pre-change state, so the check reads as "old value vs new value".
- For one-way-door design decisions, follow [`../architect/SKILL.md`](../architect/SKILL.md) (which uses [`../war-game/SKILL.md`](../war-game/SKILL.md)). Skip it for mechanical work whose shape is already concrete. A second war-game over a settled design is over-engineering (the [**laziness-protocol**](../dev-mode/references/principles/laziness-protocol.md) principle).
- Decide what fans out. Parallelize only across seams, and give each worker its own worktree or branch (the [**separate-before-serializing-shared-state**](../dev-mode/references/principles/separate-before-serializing-shared-state.md) principle). Don't over-fan.
- Record the designed phase list in your task checklist (or inline plan) as concrete items between the Phase C and Phase D entries, then execute directly without a second redundant pause unless you hit an **Always pause** gate in [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md) or a new scope/tradeoff surprise. Run each step under the Phase C loop discipline, and weave the Phase D log through them, a row as each step lands, rather than saving the whole trail for the end.

## Phase C: Run the loop

Each unit is an experiment. State the hypothesis, make the smallest change, measure against the predicate on the real artifact, keep it if it advanced, revert it if it didn't. Apply the [**sequence-verifiable-units**](../dev-mode/references/principles/sequence-verifiable-units.md) principle, verifying each unit before starting the next instead of batching checks at the end.

- Verify by inspecting the artifact, never a self-report. When something passes too easily, suspect the observation method before the system.
- Pair delegated work with a judge. If a worker games the gate, reset and harden the contract. If the gate itself is wrong, fix the gate in its own change rather than routing around it.
- A verdict is VERIFIED, NOT VERIFIED, or INCONCLUSIVE. Inconclusive is not a pass. Don't hide a negative.

## Phase D: Keep the audit trail

Log the run via [`../paper-trail/SKILL.md`](../paper-trail/SKILL.md). `battle-plan` work is usually ambitious enough to commit the trail so the reviewer can read it in the PR. The trail plus the diff is what lets the human come back and trust the work.

## Phase E: Verify and hand back

Check the whole against the Phase A predicate on the real product, not just the harness. Encode any recurring correction as a gate, a lint rule, a check, or a script (the [**encode-lessons-in-structure**](../dev-mode/references/principles/encode-lessons-in-structure.md) principle).

**Reply:** the playbook you designed, the rigor level and why, the decision-trail path, what's verified against the predicate, and what's still open.
