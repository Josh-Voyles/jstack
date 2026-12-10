---
name: dev-help
description: Guides users through setup, /dev-mode, and picking the right skill, playbook, or principle for a task. Type /dev-help with a question.
disable-model-invocation: true
---

# Dev help

Answer the user's question about these skills, hand them a prompt they can send, and link the local file the answer came from. For a help question, don't start the work. The user asked how, and a full run spends real tokens, so let them send the prompt.

A message that asks for work, such as "use dev-mode to fix this bug", is not a help question. Read [`dev-mode`](../dev-mode/SKILL.md) and do the work under it.

This file maps questions to the skills and guide pages that hold the answers. Those files own the details. Read the file you route to before you quote it, and trust it when it disagrees with this map.

## Find out what they need

Infer the need from the message and the conversation. A named situation, such as "which skill reviews a PR?", goes straight to its section. If the need is still unclear, ask one multiple-choice question with these options, then answer only the section they pick:

- Get set up
- Start a task with `/dev-mode`
- Pick a skill for a situation
- Fix a run that went wrong
- Customize skills for my workflow

Check project state when it changes the answer, and mention it only when it does:

- No `verify-*` skill or other app harness in the project means agents have no scripted way to drive the app. Mention `/make-verifier` when the question is about proving a change works.

## Get set up

1. Run `./install.sh` from the repository root to symlink `skills/` into your active harnesses (Claude Code `~/.claude/skills/`, and shared Agent Skills `~/.agents/skills/` used by Antigravity, OpenCode, and Codex). Use `./install.sh --help` for harness-specific or project-local targets.
2. Start a real task with `/dev-mode`, a goal, and a check that can pass or fail.

Installing changes nothing until you invoke a skill. The [README](../../README.md) and [guide page 1](../../docs/guide/01-setup.md) have the details. Offer to word their first prompt with them, per [`references/prompting.md`](references/prompting.md).

If cost is the worry, explain where the tokens go and how to spend fewer: subagent fan-outs (`/war-game`, `/carpet-bomb`, `/break-this`) spend extra tokens. Use smaller candidate counts, steer lighter tasks to a cheaper model tier in your harness, and save `/dev-mode` for work that needs rigor.

## Start a task with `/dev-mode`

`/dev-mode` matches the task to a playbook, copies the playbook's steps into the task checklist, and runs the other skills as the steps need them. A good prompt states the goal and how to tell it's done. It doesn't list skills, because a hand-written sequence tends to drop or reorder steps the playbook would keep. Read [`references/prompting.md`](references/prompting.md) before you help word one. [Guide page 2](../../docs/guide/02-dev-mode.md) has examples.

Start each new task with `/dev-mode`. Mid-chat, saying "new task" makes the mode match a fresh playbook. Every subagent spawned during a `/dev-mode` run receives `worker.md` and `dev-mode/SKILL.md` in its kickoff so it follows the same rules.

## Pick a skill

The default answer is `/dev-mode`, which runs most of the others when its steps need them. Name a skill directly when the user wants more or less of something than the playbook gives. Read the skill before you recommend it, and give one example prompt.

| The user wants to | Skill |
|---|---|
| Do any non-trivial task with rigor | [`/dev-mode`](../dev-mode/SKILL.md) |
| Check that the agent understood their goal and the problem before it starts | [`/say-it-back`](../say-it-back/SKILL.md) |
| Get a prompt rewritten deeper, not bigger, before sending it | [`/sharpen-prompt`](../sharpen-prompt/SKILL.md) |
| Learn the expert words for what they're building, including neighboring fields, and rewrite their description with them | [`/sound-smart`](../sound-smart/SKILL.md) |
| Stress-test a rough plan or design through frontier-round questions until every open decision is settled | [`/interrogate`](../interrogate/SKILL.md) |
| Know how code works now, or where new code should live | [`/recon`](../recon/SKILL.md) |
| Know why code is shaped this way, or where a number came from | [`/why`](../why/SKILL.md) |
| Understand a change or subsystem, explained plainly | [`/school-me`](../school-me/SKILL.md) |
| Catch up on their own recent work on a topic | [`/jog-my-memory`](../jog-my-memory/SKILL.md) |
| Catch up on what changed in this chat since their last message, with every waiting call decidable from the reply alone | [`/sitrep`](../sitrep/SKILL.md) |
| Know what a small diff could break outside itself | [`/blast-radius`](../blast-radius/SKILL.md) |
| Settle types and module shape before code that crosses a function boundary | [`/architect`](../architect/SKILL.md) |
| Get several attempts at one brief, merged into the best one | [`/war-game`](../war-game/SKILL.md) |
| Run parallel checks over slices, or race workers, and get one report | [`/carpet-bomb`](../carpet-bomb/SKILL.md) |
| Have independent adversaries review a diff and try to break it | [`/break-this`](../break-this/SKILL.md) |
| Fix a bug test-first when a cheap local test exists | [`/tdd`](../tdd/SKILL.md) |
| Apply TypeScript rules to `.ts` or `.tsx` work | [`/strict-ts`](../strict-ts/SKILL.md) |
| Strip comments before review using a fresh subagent reviewer | [`/fk-comments`](../fk-comments/SKILL.md) |
| Clean AI tells out of prose | [`/unslop`](../unslop/SKILL.md) |
| Write docs, an RFC, a README, a PR description, or a commit message to a standard | [`/write-clean`](../write-clean/SKILL.md) |
| Hear the last reply again in plain words | [`/bro`](../bro/SKILL.md) |
| Switch chat replies to ultra-terse telegraphic mode to save output tokens | [`/grunt-speak`](../grunt-speak/SKILL.md) |
| Give agents a scripted way to drive the app and prove behavior | [`/make-verifier`](../make-verifier/SKILL.md) |
| Bring a verification skill and its feature map back in line with the app | [`/audit-verifier`](../audit-verifier/SKILL.md) |
| Vet a performance number before reporting or acting on it | [`/sniff-test`](../sniff-test/SKILL.md) |
| Run a large or cross-cutting change, or one to review after stepping away | [`/send-it`](../send-it/SKILL.md) |
| Keep a decision log during a run, and review it afterward | [`/prove-it`](../prove-it/SKILL.md) |
| Turn what a finished task taught into skill edits | [`/postmortem`](../postmortem/SKILL.md) |
| Stop agents from repeating the same mistakes in this repo | [`/fix-mistakes`](../fix-mistakes/SKILL.md) |
| Audit agent-facing prose, replace enforceable rules with code and checks, and prune the rest by blinded ablation | [`/prune-docs`](../prune-docs/SKILL.md) |
| Find their way around these skills | `/dev-help` |

If a skill directory next to this one is missing from the table, read its frontmatter and route by its description. The 24 principles live under `dev-mode/references/principles/` and are covered below.

Close calls:

- `/say-it-back` plays back your goal in one turn. `/sharpen-prompt` rewrites one prompt before you send it. `/interrogate` interviews you across frontier rounds until every branch of a plan or design is settled.
- `/recon` explains what the code does. `/why` explains the reasons. `/school-me` runs one or both and explains the result plainly.
- `/war-game` gives every worker the same brief and merges the best parts. `/carpet-bomb` splits work into slices or a race and returns one report.
- `/break-this` reviews the diff. `/blast-radius` looks for breakage outside the diff and proves the one fact that makes the change safe.
- `/jog-my-memory` rebuilds context across recent chats and the shared record. `/sitrep` covers only this chat since the user's last message. Resuming one specific chat or branch is the Session pickup playbook.
- `/send-it` designs one rigorous run. The Autonomous run playbook drives one task to a finish condition.
- `/fix-mistakes` starts from recurring agent mistakes and encodes fixes. `/prune-docs` audits existing docs, rules, and skills top-down and deletes prose that fails blinded ablation.
- `/unslop` cleans AI tells from prose. `/bro` restates the last reply in plain human English. `/grunt-speak` switches ongoing chat replies to ultra-terse telegraphic mode to save output tokens.

## Playbooks and principles

Playbooks are step lists inside `/dev-mode`, not standalone skills, so they have no slash command. Inside `/dev-mode`, describing the task picks one, and these phrases name one directly:

- "babysit this pr" or "check on pr 123" runs Babysit. It drives the PR to merge-ready and stops there. It doesn't merge unless the user asks to merge, land, or ship.
- "land the stack" runs Shipping.
- "take over this branch" runs Session pickup.
- "pause safely" runs Pause safely.
- "full autopilot on this queue" runs Autopilot-full. "autopilot, don't merge" runs Autopilot-stack.
- "run the eval playbook" runs Eval.

The Playbooks section of [`dev-mode`](../dev-mode/SKILL.md) lists every playbook. [Guide page 6](../../docs/guide/06-verify-and-ship.md) covers opening, babysitting, and landing a PR.

For work that spans phases or stacked PRs, asking `/dev-mode` for a plan runs the [Multi-phase plan playbook](../dev-mode/playbooks/multi-phase-plan.md), which writes the plan and doesn't implement it. For a design question, the Prototype playbook or `/architect` settles it in code first.

Principles are one-rule reference docs under `dev-mode/references/principles/` that `/dev-mode` reads and cites in its replies. Steer any run with their names, as in "apply prove it works. show me the real output." [Guide page 8](../../docs/guide/08-principles.md) lists them.

## Fix a run that went wrong

| Symptom | Fix |
|---|---|
| The mode faded over a long chat | Re-invoke `/dev-mode` when starting a new task or after context compaction. |
| A question got treated as the next step of the last task | Say "new task", or say the turn doesn't need `/dev-mode`. |
| Runs cost more than expected | Use fewer parallel candidates/slices, switch to a lighter model tier for routine work, and reserve `/dev-mode` for non-trivial tasks. |
| Parallel agents overwrote each other | Give each agent its own git worktree or isolated workspace. |
| An overnight run moved but finished nothing | An autonomous loop needs a checkable predicate that can pass or fail, not a duration. See [guide page 7](../../docs/guide/07-overnight.md). |
| The reply claims success from a green build | Ask for the real command, flow, stored value, or profile. That's the prove-it-works principle. |

For a run that drifts, [`references/prompting.md`](references/prompting.md) has one-line steers. [Guide page 10](../../docs/guide/10-recipes-and-pitfalls.md) has more pitfalls and the recipes worth copying.

## Customize skills for my workflow

- Edit [`dev-mode`](../dev-mode/SKILL.md) or its playbooks directly to change defaults.
- [`/postmortem`](../postmortem/SKILL.md) after a session turns its lessons into skill edits you approve.
- `/dev-mode write a skill for <workflow>` runs the authoring playbook. The eval playbook tests a skill change blind.
- Fix a misbehaving skill in its own PR, not inside the feature work where it went wrong.

[Guide page 9](../../docs/guide/09-make-it-yours.md) covers each of these.

## Reply

Lead with the answer. Give at most one example prompt in a code block, adapted from [`references/recipes.md`](references/recipes.md) when one fits, then the link to that file. Keep it short unless the user asked for the whole map.
