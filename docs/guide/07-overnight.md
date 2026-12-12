# Run work while you sleep

Pick a task with a local check you trust. A parser migration is a good candidate if you can count the remaining callers and replay fixtures. “Improve the parser for four hours” gives the agent a deadline but no way to tell when it has succeeded.

## Hand off one task

```text
/dev-mode I'm stepping away. Migrate callers to the new parser in a fresh worktree off main.
Done means no old callers, all parser fixtures pass, and the obsolete API is gone.
Keep a local decision log. Don't commit or use the network.
Stop after five attempts or two hours, whichever comes first. If blocked, report why.
```

[Run to done](../../skills/dev-mode/playbooks/run-to-done.md) handles one task. Give it a workspace, a finish check, the changes it can make, and a limit. If you want local commits, say so. “I'm stepping away” changes how often the agent checks in. The [permissions](../../skills/dev-mode/references/safety-gates.md#unattended-work) still come from your request.

The agent checks the starting state, makes one small change, and reruns the deciding check. It keeps progress and undoes only its own unsuccessful edits. It stops when the check passes, you ask it to stop, the budget runs out, or two attempts produce no new evidence. If you leave out the budget, the default is five attempts.

Suppose a fixture depends on a secret the agent doesn't have. It can still check callers and run the other fixtures. The handoff should name the blocked test and leave the migration unverified. The agent can't weaken that test or reach a live service to finish.

## Pause or review the run

Ask the agent to [pause safely](../../skills/dev-mode/playbooks/pause-safely.md) for a summary you can paste into a fresh chat. [Resume work](../../skills/dev-mode/playbooks/resume-work.md) checks the current state and uses the permissions in your new request.

For a quick update, use [`/sitrep`](../../skills/sitrep/SKILL.md). For a decision you want to audit, ask:

```text
/paper-trail why did we keep the last parser change? show the evidence and what still needs checking.
```

[`/paper-trail`](../../skills/paper-trail/SKILL.md) records each decision, reason, evidence, and result in `decisions.tsv` when file writes are allowed. Multiple owners use separate `.audit/<slug>.tsv` files. The logs stay local unless you authorize sharing them.

## Hand off a PR queue

[PR autopilot](../../skills/dev-mode/playbooks/pr-autopilot.md) handles a named queue. Give each writer a separate workspace when delegating. Otherwise, the agent can work through the queue serially. An independent verifier must check each PR's head and base before it lands.

**`stack` is the default.** The agent checks the changes locally and hands back drafts, evidence, and any open questions. It always hands off when a merge could deploy, its effects are unclear, or the project requires a human release.

```text
/dev-mode check the five changes below in stack mode. Use local worktrees only.
Hand back a draft for each change. Stop after two hours or when no permitted work remains.
```

**`full` requires an explicit merge grant** for named PRs in a non-deploying GitHub repository. The grant covers only those merges. Pushing, retargeting, or replying to a review needs separate permission.

```text
/dev-mode full autopilot for PRs 123 and 124 on github.com/<owner>/<repo>.
Read their status and merge only those PRs after independent verification and green CI.
Stop after one hour or if any other write is needed.
```

For a larger project that doesn't fit either playbook, use [`/battle-plan`](../../skills/battle-plan/SKILL.md) to define phases and checks before starting.

Next: [Steer with principle names](./08-principles.md).
