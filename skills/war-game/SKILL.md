---
name: war-game
description: "Spawn N parallel candidates on one task, pick a base, and graft winners. Use for /war-game."
disable-model-invocation: true
---

# War game

Open a task checklist (or track inline if no checklist tool is available) with one entry per phase (Frame, Fan out, Cross-judge, Pick, Graft, Verify) before launching anything. Read [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md) first so standalone runs keep all **Always pause** and data hygiene rules intact.

## Phase A: Frame

Every candidate gets the same prompt, so the prompt is the contract.

1. State the artifact each candidate is producing.
2. Derive the rubric, 3-6 concrete gradeable criteria for what success looks like on *this* task. It is the picker's tool in Phase D. Candidates only see the task.
3. Choose the candidate count (default 3; spawn more for multiple design directions, fewer for narrow tasks). When the harness supports multi-model subagents, assign diverse models/vendors across seats; otherwise run fresh independent subagents on the default model and note that cross-vendor diversity was unavailable.
4. Give each candidate its own isolated output location: a git worktree where possible, otherwise a gitignored project scratch dir (`.scratch/war-game-<slug>/candidate-<n>/`) or a private `chmod 700` dir created with `mktemp -d` under `${TMPDIR:-/tmp}` (never world-readable `/tmp` paths), per the [**separate-before-serializing-shared-state**](../dev-mode/references/principles/separate-before-serializing-shared-state.md) principle.

## Phase B: Fan out

Spawn all N candidate subagents in parallel (in the background when supported), each with `Read <dev-mode-dir>/worker.md before anything else.` as its first line (pointing to [`../dev-mode/worker.md`](../dev-mode/worker.md)), plus the task, the path to the shared grounding, its own output path, and instructions to produce the artifact and a short rationale naming the alternatives it considered and what it rejected. Pass the same `worker.md` first line to the Phase C judge so every spawned subagent inherits operator safety gates even when `war-game` runs standalone.

If a candidate produces no output, proceed with N-1 and note the dropout.

## Phase C: Cross-judge

After all Phase B candidates complete, spawn one read-only judge subagent (instructed not to edit files). Prefer a model from another vendor when the harness supports multi-model subagents; otherwise use a fresh independent subagent and note that cross-vendor judging was unavailable. While you read in Phase D, the judge scores each candidate, by path label, on each rubric criterion and recommends a base.

## Phase D: Pick a base

Read every candidate end to end before picking. Score each against the rubric criterion by criterion, not on holistic feel, and compare with the cross-judge when Phase C ran one. Agreement on the base confirms the pick. Disagreement means one of you is biased or the rubric was ambiguous. Read both rationales before deciding.

Pick the base a future maintainer can extend most easily without breaking invariants. When two feel tied, prefer the cleaner boundary or smaller API, per the Laziness Protocol.

## Phase E: Graft

Walk each losing candidate once more for what is worth porting into the base, usually one or two things per candidate, not most of it. Fold each graft in by hand, per the [**redesign-from-first-principles**](../dev-mode/references/principles/redesign-from-first-principles.md) principle, so the result stays coherent under one mental model. Don't paste mechanically.

If the candidates converge on one shape, that is strong agreement. Note it and ship the consensus shape. No graft is needed. If they wildly diverge, Phase A was under-specified. Reframe and re-run rather than averaging the divergence.

## Phase F: Verify

Verify the synthesized artifact like any other output, per the [**prove-it-works**](../dev-mode/references/principles/prove-it-works.md) principle. If verification finds a problem the war-game missed, either Phase A was wrong (re-frame and re-run) or a candidate caught it and you missed the graft (go back to Phase E). Don't paper over it.

## Outputs

One synthesized artifact, with a short synthesis note alongside naming the base and why, the cross-judge's verdict or that cross-vendor judging was unavailable, each graft with its source candidate, what was rejected and why, any convergence or dropouts, and the verification result.
