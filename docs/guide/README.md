# The jstack guide

These skills work best when you stop micromanaging the agent. You describe what you want and how you'll know it's done. `/dev-mode` picks the playbook, runs the other skills as the steps need them, and shows you the evidence. This guide teaches that habit with realistic prompts.

Here's what you'll learn:

1. [Set up jstack](./01-setup.md). Install the skills into Claude Code, Antigravity, OpenCode, and Codex, and run a first task.
2. [Route work through `/dev-mode`](./02-dev-mode.md). Give it a goal and watch it pick a playbook.
3. [Understand the code](./03-understand.md). A read-only investigation, then `/code-recon`, `/why`, `/school-me`, and `/jog-my-memory` before you edit anything.
4. [Design the change](./04-design.md). `/interrogate`, `/architect`, `/war-game`, `/fan-out`, `/break-this`, prototypes, and plans before code locks in a shape.
5. [Build and clean the change](./05-build-and-clean.md). The build playbooks, `/tdd`, `/unslop`, and `/kill-comments`.
6. [Verify and ship](./06-verify-and-ship.md). Check behavior locally, report gaps, and prepare a focused PR.
7. [Run work while you sleep](./07-overnight.md). Set limits for one task or a PR queue and review the decision log.
8. [Steer with principle names](./08-principles.md). Use any of 22 principles to redirect work mid-task.
9. [Make it yours](./09-make-it-yours.md). `/postmortem`, `/mistake-proof` for repeated mistakes, `/prune-rules`, and how to test a skill change.
10. [Recipes and pitfalls](./10-recipes-and-pitfalls.md). Prompts to copy and mistakes to skip.

Read the pages in order the first time. After that, each page stands alone.

When you're stuck, or can't tell which skill fits, type [`/dev-help`](../../skills/dev-help/SKILL.md) with your question:

```text
/dev-help which skill should i use to review this branch?
```

It answers, hands you a prompt to send, and links the skill or guide page the answer came from. The work starts when you send that prompt. In interactive OpenCode V2, select `@dev-help` from the picker. See [setup](./01-setup.md#run-your-first-task) for model runs from the command line.

## If you only remember one thing

Give the agent a goal and a way to check it, in your own words:

```text
/dev-mode the export writes duplicate rows when a retry lands mid-run. repro first, then fix and verify.
```

You don't need to name a playbook or list skills. "repro first" and a checkable outcome are all the routing signal `/dev-mode` needs. It matches the Bug fix playbook, copies the steps into your task checklist, and calls the right skills as each step fires.

Next: [Set up jstack](./01-setup.md).
