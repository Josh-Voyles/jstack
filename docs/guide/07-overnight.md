# Run work while you sleep

This is the payoff for everything before it. An agent you can trust to verify its own work is an agent you can leave alone with a hard task. What makes that safe isn't hope. It's a checkable finish condition, an isolated git worktree, and a decision log you audit in the morning.

## Earn the trust before the loop

A loop you don't trust just produces unchecked work faster, and the mess compounds with every iteration. Before you leave one running, check that it has earned it:

- You've done the task once by hand, or watched an agent do it, so you know what good looks like.
- The agent has the tools and signals you'd use yourself: the verification skill, the profiler, the logs.
- Every stage proves its work and can stop the line when the work misses the bar.
- You've read a few transcripts and turned the repeated failures into tools, skills, or checks.

Make the loop autonomous only after all four hold. Until then, run it while you watch.

## The overnight contract

A good handoff has the goal, the finish condition, permissions, and an escape hatch. It doesn't need to be long:

```text
/dev-mode im going to bed. migrate every caller to the new parser in a fresh worktree off <base>.
done means zero old callers, all parser fixtures pass, old api deleted.
keep a decision log and commit in that worktree. keep the run local.
keep iterating until done. if you're truly stuck after a few hours, stop and write up why.
```

Walk through what each line buys you:

- "im going to bed" sets the cadence. The agent keeps working within the same permissions. The [Safety Gates](../../skills/dev-mode/references/safety-gates.md) still apply.
- "done means..." turns the goal into checks every iteration can run.
- "fresh worktree off `<base>`" keeps the run from colliding with anything else you have open.
- "keep the run local" excludes network access. The prior sentence authorizes a decision log and commits in the named worktree. A report-only request would return findings in chat.
- The [Run to done playbook](../../skills/dev-mode/playbooks/run-to-done.md) drives a single unattended task against that finish condition (using `schedule` in Antigravity, or `rex`, cron, or an explicit iteration loop on OpenCode, Codex, and Claude Code).
- The escape hatch lets it stop at a genuine dead end and write up why, which beats eight hours of creative goal reinterpretation.

For a multi-part or cross-cutting program that no narrower playbook fits, `/dev-mode` routes to [`/battle-plan`](../../skills/battle-plan/SKILL.md) to design the phases and wire in the decision log (proceeding immediately without pausing for a pre-run checkpoint when you already gave an overnight directive and a checkable done predicate on local reversible work).

To stop a run on purpose, tell the agent to pause. [Pause safely](../../skills/dev-mode/playbooks/pause-safely.md) stops at a safe boundary and leaves a resume capsule in chat. It writes a checkpoint only when you authorize the relevant local writes. In a fresh chat, [Resume work](../../skills/dev-mode/playbooks/resume-work.md) uses the capsule or note as evidence and follows the new request's permissions. Saying "keep going" never triggers a pause.

## What the loop does all night

```mermaid
flowchart TD
    A[Check the finish condition] --> B[Make the smallest justified change]
    B --> C[Verify against the real artifact]
    C --> D{Progress?}
    D -->|Yes| E[Commit]
    D -->|No| F[Discard]
    E --> G[Log one decision row]
    F --> G
    G --> A
```

One change, one check, one log row, every iteration. Changes that didn't help get discarded, not left to ride. A plateau means pivot, not stop, and the finish condition never quietly relaxes to declare victory.

## The morning audit

[`/paper-trail`](../../skills/paper-trail/SKILL.md) is what makes the run reviewable. Each row records the time, phase, decision, reason, an evidence pointer, and the result, in a TSV at `decisions.tsv` (or per-owner `.audit/<slug>.tsv` trails when several runs or owners share a directory, avoiding single-file write races). It stays local by default. Commit it when the work is ambitious enough that a reviewer needs the trail to trust the result.

When you're back, ask for the run in review form:

```text
/paper-trail catch me up on what you did last night
```

When delegation is allowed, the skill uses an independent reviewer subagent to read the trail and transcript. Read the Attention section first, then the log rows it points at. You're auditing decisions, not re-reading the whole night.

For a quick status instead of an audit, run [`/sitrep`](../../skills/sitrep/SKILL.md) in the chat that ran the work. It reads only, and tells you in plain words what changed since your last message, with the screenshots and small diagrams the work produced. Then it lists each call waiting on you, such as a merge, an approval, or a choice between options, with its pick, the evidence, and the risk, so you can decide from the reply alone.

## When the night holds a queue, not a task

The contract above drives one task to one finish condition. Some nights hold more: a queue of independent CRs/PRs or a whole program. One playbook and one skill scale the same trust up.

[PR autopilot](../../skills/dev-mode/playbooks/pr-autopilot.md) assigns one owner to each change. Use isolated worker worktrees, per-owner `.audit/<slug>.tsv` trails, and periodic coordinator ticks only within the run's permissions. An independent verifier checks each landing head and base. Neither mode grants publishing, retargeting, or force-pushing.

- **`stack` mode (default, always used on `code.amazon.com` and AWS/GovCloud/SAP infra repos, including GitHub-hosted infra repos where merge triggers a deploy pipeline):** Runs the allowed build and verification work, then hands off for operator review and ship. Only stack a branch when it builds on another change.

```text
/dev-mode autopilot the five changes below in stack mode. keep the work local; i'll publish and land it in the morning.
```

- **`full` mode (explicit GitHub merge grant on non-deploying repos only):** Runs independent changes off trunk and merges only verified heads against their verified bases.

```text
/dev-mode full autopilot for PRs 123 and 124 on github.com/<owner>/<repo>. i grant merge for those PRs after independent verification. stop if any other write is needed.
```

A whole program, such as a migration across many packages, has no playbook of its own. `/dev-mode` routes multi-part or cross-cutting programs to [`/battle-plan`](../../skills/battle-plan/SKILL.md), which designs one rigorous run for it:

```text
/dev-mode migrate every package to the new store. own it until each one is converted and verified. i'll check in twice a day.
```

## Coordinate multi-stream work

When delegation is allowed, one coordinator can dispatch isolated workers to run workstreams in parallel. The coordinator leaves edits to the workers. Give each worker the exact workspace and artifact, permitted reads and network access, writes, and delegation. Leaf workers read [`worker.md`](../../skills/dev-mode/worker.md) first, plus any targeted stack or principle paths. Delegated playbook or PR owners also read `dev-mode/SKILL.md`.

One prompt can carry a multi-stream effort from research through execution:

```text
/dev-mode refactor this repo so its architecture is more agent friendly. use /mistake-proof and /architect on past commits and review comments to find the mistakes agents make most here. use /jog-my-memory for context from past chats. answer open questions with prototypes instead of asking me. come back with a plan backed by real data. once i approve it, run it with autopilot (stack or full mode, ask me which).
```

**Pitfall:** a duration is not a finish condition. "work on this for 4 hours" gives the agent nothing to check, and you'll wake up to four hours of motion instead of a result. Give the loop a predicate that can pass or fail.

Next: [Steer with principle names](./08-principles.md).
