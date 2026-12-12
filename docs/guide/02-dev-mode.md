# Route work through `/dev-mode`

`/dev-mode` is the front door. You give it a goal, it matches one of twenty playbooks, copies that playbook's steps into the task checklist, and calls the other skills as the steps need them. In this page you learn what a good prompt looks like, and how little of one you actually need.

## What happens to your prompt

```mermaid
flowchart TD
    A[Your prompt] --> B[dev-mode]
    B --> C[Read the Principles section]
    C --> D{Match the task}
    D -->|Read-only question| E[Investigation]
    D -->|AWS CDK/CFN/Ansible/SSM/IAM/SAP infra| L["Infra change (precedence over Bug/Feature/Refactor)"]
    D -->|Defect| F[Bug fix]
    D -->|New behavior| G[Feature]
    D -->|Structure only| H[Refactoring]
    D -->|Measured slowness| I[Perf fix]
    D -->|Large work or no match| J[battle-plan]
    E --> K[Verify and report]
    L --> K
    F --> K
    G --> K
    H --> K
    I --> K
    J --> K
```

The diagram shows the common routes. **Infra change** takes precedence over Bug fix, Feature, and Refactoring whenever AWS CDK, CloudFormation, Ansible, SSM, IAM/networking, or SAP infrastructure is in scope (borrowing Bug fix's offline repro or Refactoring's characterization pin as needed). There are also playbooks for hillclimbing a metric, read-only forensics (live capture or captured trace), prototypes, writing and blind-evaluating skills, running a task to done, opening a CR or PR, babysitting a CR/PR or stack to merge-ready, shipping a verified stack, running a queue on PR autopilot (`stack` default or GitHub `full` mode), resuming work, pausing safely, multi-phase plans, and worktree/cache cleanup. The [playbook directory](../../skills/dev-mode/playbooks/) has the full set.

## Say the goal, not the ceremony

You don't write a spec. You say what's wrong or what you want, plus anything you already know that saves the agent time:

```text
/dev-mode users get two notifications after a retry. repro first, then fix and verify.
```

That's a Bug fix prompt. "repro first" is a real constraint, not politeness, and the playbook honors it. Watch the task checklist fill with the Bug fix steps.

## What goes in a prompt

A useful prompt carries up to five things, and each one fits in a sentence:

- **The goal.** Say what's wrong, or what you want.
- **The done check.** It must be able to pass or fail. "Make it better" and "work on it for an hour" aren't checks.
- **The proof you want to see.** Ask for the real command output, a video of the flow, the stored value, or a before-and-after number.
- **What you already know.** A symptom, a repro step, a log line, or a link saves the agent a search.
- **The real constraints.** "repro first", "don't change any code yet", "zero behavior change", and "let me review before proceeding" each change what the agent does.

Here's one prompt with all five:

```text
/dev-mode the csv export drops its last row since yesterday's deploy. failing job id is 4812. repro first, then fix. done means the 60k-row fixture exports every row. show me the row counts before and after.
```

Two things are worth leaving out:

- **The how.** Say what to achieve, and leave the agent room to find a better path than the one you'd pick. The same goes for a list of skills, covered in the pitfall below.
- **Your theory of the cause, at first.** A stated guess narrows the search to wherever you pointed. Let the agent restate the problem before you share your hunch.

For a noisy report, such as a long thread or a vague bug, make the restatement the first step:

```text
/dev-mode read this thread. restate the underlying issue in your own words, in plain english. don't change any code yet.
```

A misreading shows up in the restatement, before any code exists. Correct it there, and it costs you one message instead of one wrong fix. For the restatement alone, with no playbook, send a one-line playback prompt: `restate my goal and underlying problem in plain English before changing code`.

When you're unsure whether a prompt is aimed right, run [`/sharpen-prompt`](../../skills/sharpen-prompt/SKILL.md) first (it rewrites your prompt deeper, not bigger, without running the task):

```text
/sharpen-prompt write a migration guide for the v2 config format.
```

When you can't name what you're after, run [`/sound-smart`](../../skills/sound-smart/SKILL.md) on your own description and files to learn expert terms from your domain and neighboring fields and rewrite your prompt with them:

```text
/sound-smart the settings page saves some fields right away and others only on submit, and people lose edits.
```

## Follow up short

When the conversation already carries the context, the prompt shrinks to almost nothing. All of these are enough:

```text
/dev-mode do it
```

```text
continue
```

```text
keep going until done
```

Short works because the playbook holds the structure. Your words carry the intent, and the skill carries the rigor.

## Switch tasks with "new task"

A long chat accumulates context from the last task. When you change subjects, say so:

```text
/dev-mode new task. figure out why the cache entry survives logout. don't change any code yet.
```

"new task" tells `/dev-mode` to re-match rather than continue the prior playbook. "don't change any code yet" pins this one to Investigation. Without those two phrases, a mode mid-Feature tends to treat your question as the next feature step.

## Give parallel work its own worktree

If you run several agents against one repository at once, they will fight over the working tree, the ports, and the build output. Ask for a fresh git worktree (or an isolated workspace in harnesses that support branching/sharing workspaces) up front:

```text
/dev-mode new task. branch off <base> in a fresh worktree, then port the parser change there.
```

Each task in its own branch and worktree means no agent stomps another's files. The [Open PR playbook](../../skills/dev-mode/playbooks/open-pr.md) already works from a worktree for code changes, so mostly you only say this when a specific base or location matters.

Worktrees accumulate. When disk gets tight, ask:

```text
/dev-mode what's eating my disk? prune the worktrees that are safe to prune.
```

The [Worktree cleanup playbook](../../skills/dev-mode/playbooks/worktree-cleanup.md) classifies every worktree by merge state, uncommitted work, and recent session activity. It deletes only what that evidence clears and pauses for your call on anything holding uncommitted work.

## Leave it running

When you step away, say what done means and go:

```text
/dev-mode im stepping away. keep going until the migration check reports zero old callers. log your decisions.
```

Work you'll review later routes through [`/battle-plan`](../../skills/battle-plan/SKILL.md), which designs the run's phases and keeps a [`/paper-trail`](../../skills/paper-trail/SKILL.md) decision log. [Run work while you sleep](./07-overnight.md) covers the full overnight contract.

**Pitfall:** don't enumerate skills in your prompt ("use /architect, then /war-game, then /break-this..."). The playbook already sequences them, and a hand-written sequence usually reorders or drops steps the playbook would have kept. Name a skill only when you want to override a specific choice.

Read [`dev-mode`](../../skills/dev-mode/SKILL.md) itself for the full routing rules.

Next: [Understand the code](./03-understand.md).
