---
name: fan-out
description: "Fan out N parallel workers across independent slices or races into one report. Use for /fan-out."
disable-model-invocation: true
---

# Fan out

## Start

Open a task checklist (or track inline if no checklist tool is available) with one entry per phase before launching anything. Read [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md) first so standalone runs keep all **Always pause** and data hygiene rules intact.

1. Frame
2. Fan out
3. Aggregate
4. Report

## Phase A: Frame

1. State the done predicate and the artifact or report the run must return.
2. Choose the shape. Partition into slices, race N workers on identical briefs, or mix both. For a race or mixed shape, declare `first pass`, `rank all`, or `best-of` before spawning.
3. Choose the worker tier. Use a lighter/faster model tier when available for routine slices or verification passes, and the default model for complex slices. For a model race (when the harness supports multi-model subagents), name each arm's model up front.
4. Give each worker its own writable output (separate git worktree or scratch directory) when it writes. When workers verify or measure commits, each brief names the exact SHAs. A measurement brief also names the method (sample count, what one sample is, order). The worker records both in its result.

## Phase B: Fan out

Spawn all N worker subagents in parallel (in the background when supported). Isolate writers in separate git worktrees or isolated workspaces checked out to the target branch or SHA. Start every worker kickoff with `Read <dev-mode-dir>/worker.md before anything else.` (pointing to [`../dev-mode/worker.md`](../dev-mode/worker.md)) so spawned subagents inherit operator safety gates even when `fan-out` runs standalone.

Every brief stands alone. Include the goal, scope, exact slice or race arm, how to verify, and what to report. Reports use `PASS`, `ISSUES`, or `BLOCKED` with evidence. A worker that can prove a defect reports `ISSUES` and lists every issue it can prove, not only the first.

If a worker drops out, proceed with N-1 and note it.

## Phase C: Aggregate

Read the terminal results. Drop a result that does not record the SHAs and method its brief names, and respawn that worker once. After a second miss, record a gap. A gap does not count as a pass. For coverage, every required slice needs a result. For a race, apply the selection rule declared up front. Use first pass, rank all, or best-of. Do not paste raw worker dumps.

## Phase D: Report

Return one consolidated in-chat report with a result table, issue one-liners, gaps or dropouts, and the race rule when used.
