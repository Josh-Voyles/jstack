# dev-skills

Portable Agent Skills for rigorous software engineering across **Claude Code**, **Antigravity**, **OpenCode**, and **Codex**.

The goal is not to maximize lines of code. It is to go deep first, verify against the real artifact, and keep diffs small enough to parallelize with confidence.

## Install

Run `./install.sh` from the repository root to symlink every skill in [`skills/`](./skills/) into your harness directories:

```bash
./install.sh
```

By default this links into:
- `~/.agents/skills/` (shared Agent Skills path discovered by **Antigravity**, **OpenCode**, and **Codex**)
- `~/.claude/skills/` (**Claude Code**)

Other options:

```bash
./install.sh --dry-run                 # preview without modifying disk
./install.sh --all                     # also link ~/.gemini/config/skills and ~/.config/opencode/skills
./install.sh --project /path/to/repo   # install project-locally into .agents/skills
./install.sh --exclude jog-my-memory   # skip specific skills (repeatable)
./install.sh --uninstall               # remove only symlinks pointing into this repo
./install.sh --help
```

## Quick start

Invoke [`/dev-mode`](./skills/dev-mode/SKILL.md) at the start of any non-trivial task, stating the goal and how to verify it is done:

```text
/dev-mode this pr has a subtle bug where the scroll drifts every 750ms even when idle. repro first, then fix and verify.
```

```text
/dev-mode add a --json flag to this command. text output stays byte-identical. verify both.
```

New here or unsure which skill fits? Read the [guide](./docs/guide/README.md) or ask [`/dev-help`](./skills/dev-help/SKILL.md).

## How `/dev-mode` works

When invoked, [`/dev-mode`](./skills/dev-mode/SKILL.md):

1. Matches your task to one of twenty-two [playbooks](./skills/dev-mode/playbooks/) and copies its steps into your task checklist.
2. Routes to the other skills as steps need them (`why`, `architect`, `war-game`, `carpet-bomb`, `break-this`, `unslop`, `fk-comments`, `write-clean`, `tdd`, and the 24 principles).
3. Hands every spawned subagent [`worker.md`](./skills/dev-mode/worker.md) and [`dev-mode/SKILL.md`](./skills/dev-mode/SKILL.md) so delegates follow the same bar.
4. Uses each harness's active model by default, with lighter tiers for routine slices and diverse models/vendors when the harness supports multi-model subagents.

<details>
<summary>The twenty-two playbooks</summary>

| Playbook | For |
|---|---|
| [investigation](./skills/dev-mode/playbooks/investigation.md) | Read-only question: how does X work, why was Y built this way, are we sure. |
| [bug fix](./skills/dev-mode/playbooks/bug-fix.md) | Reproduce a defect, root-cause it, and fix with runtime evidence. |
| [perf](./skills/dev-mode/playbooks/perf-issue.md) | Trace a measured slowness and improve it against a baseline. |
| [hillclimb](./skills/dev-mode/playbooks/hillclimb.md) | Sustained, scientific improvement of one metric against a target, looping hypotheses with before/after measurement and one commit per accepted win. |
| [runtime forensics](./skills/dev-mode/playbooks/runtime-forensics.md) | Diagnose a live symptom (leak, idle-CPU spin, glitch) from instrumentation. |
| [trace forensics](./skills/dev-mode/playbooks/trace-forensics.md) | Diagnose a captured profiling artifact (cpuprofile, trace, spindump, heap snapshot). |
| [feature](./skills/dev-mode/playbooks/feature.md) | New or changed behavior, built from a named data shape. |
| [refactoring](./skills/dev-mode/playbooks/refactoring.md) | Behavior-preserving change to structure or shape. |
| [prototype](./skills/dev-mode/playbooks/prototype.md) | Throwaway sketch to make a design or behavioral decision cheaply, or to settle an empirical fork by observing it. |
| [visual parity](./skills/dev-mode/playbooks/visual-parity.md) | Pixel-exact UI equivalence between two implementations. |
| [authoring a skill](./skills/dev-mode/playbooks/authoring-a-skill.md) | Writing or editing a `SKILL.md`. |
| [eval](./skills/dev-mode/playbooks/eval.md) | Test how a skill or prompt change affects agent behavior, blinded. |
| [babysit](./skills/dev-mode/playbooks/babysit.md) | Drive a PR or stack to merge-ready: conflicts, review threads, CI. |
| [shipping](./skills/dev-mode/playbooks/shipping.md) | Independently verify a green stack, then land the contiguous verified run bottom-up via `gh`. |
| [autonomous run](./skills/dev-mode/playbooks/autonomous-run.md) | Drive a long task to a checkable finish condition without stopping. |
| [autopilot-full](./skills/dev-mode/playbooks/autopilot-full.md) | Run independent PRs to merged with one owner per PR and independent swarm verification. |
| [autopilot-stack](./skills/dev-mode/playbooks/autopilot-stack.md) | Autopilot-full without merging: build and verify PRs for operator review. |
| [session pickup](./skills/dev-mode/playbooks/session-pickup.md) | Resume or take over a prior agent's in-flight work. |
| [pause safely](./skills/dev-mode/playbooks/pause-safely.md) | Suspend in-flight work cleanly so it can be resumed later. |
| [multi-phase plan](./skills/dev-mode/playbooks/multi-phase-plan.md) | Work that spans phases or stacked PRs. |
| [worktree cleanup](./skills/dev-mode/playbooks/worktree-cleanup.md) | Reclaim disk by pruning merged or abandoned worktrees and stale iOS simulators, safety-gated. |
| [opening a pr](./skills/dev-mode/playbooks/opening-a-pr.md) | Open a ready PR from small ordered commits with a conventional commits title and a briefing-style body. |

</details>

## Skills

`/dev-mode` invokes most of these automatically when a playbook step triggers them. Call any skill directly when you want it on its own:

<details>
<summary>All skills</summary>

| Skill | Use it when |
|---|---|
| [`/dev-mode`](./skills/dev-mode/SKILL.md) | Default entry point for any non-trivial task. |
| [`/dev-help`](./skills/dev-help/SKILL.md) | Unsure which skill, playbook, or principle fits. |
| [`/say-it-back`](./skills/say-it-back/SKILL.md) | Have the agent play back your goal and problem before starting. |
| [`/sharpen-prompt`](./skills/sharpen-prompt/SKILL.md) | Make a prompt deeper, not bigger, before sending it. |
| [`/sound-smart`](./skills/sound-smart/SKILL.md) | Learn the expert vocabulary and neighboring-field terms for what you are building, then rewrite your description with them. |
| [`/interrogate`](./skills/interrogate/SKILL.md) | Relentlessly interview you in frontier rounds until every branch of a plan or design is settled. |
| [`/recon`](./skills/recon/SKILL.md) | Walkthrough of how a subsystem works. |
| [`/why`](./skills/why/SKILL.md) | Understand why something was built this way from git/PR history and records. |
| [`/jog-my-memory`](./skills/jog-my-memory/SKILL.md) | Rebuild recent context on a topic from session history, live state, and shared records. |
| [`/sitrep`](./skills/sitrep/SKILL.md) | Summarize what changed since your last message with every waiting decision actionable from the reply alone. |
| [`/blast-radius`](./skills/blast-radius/SKILL.md) | Find what a small change could break elsewhere and prove safety by running code. |
| [`/architect`](./skills/architect/SKILL.md) | Settle caller usage, types, and module shape before writing boundary-crossing code. |
| [`/war-game`](./skills/war-game/SKILL.md) | Run N parallel candidates on the same task, pick a base, and graft the strongest parts of the losers. |
| [`/carpet-bomb`](./skills/carpet-bomb/SKILL.md) | Fan out N parallel workers across independent slices or races and return one report. |
| [`/break-this`](./skills/break-this/SKILL.md) | Adversarial review of a diff or design where only findings proven by a run survive. |
| [`/postmortem`](./skills/postmortem/SKILL.md) | Mine a finished session for durable learnings and turn them into skill edits. |
| [`/fix-mistakes`](./skills/fix-mistakes/SKILL.md) | Eliminate recurring agent mistakes in a repo at the highest level that works (architecture, types, lints, tests, docs last). |
| [`/prune-docs`](./skills/prune-docs/SKILL.md) | Audit agent-facing markdown, replace enforceable rules with code/lints/tests, and prune the rest by blinded ablation. |
| [`/school-me`](./skills/school-me/SKILL.md) | Plain, diagram-backed explanation of a change or subsystem combining `/recon` and `/why`. |
| [`/tdd`](./skills/tdd/SKILL.md) | Fix a bug test-first when a cheap local test path exists. |
| [`/sniff-test`](./skills/sniff-test/SKILL.md) | Vet any measured speedup or regression before reporting or acting on it. |
| [`/fk-comments`](./skills/fk-comments/SKILL.md) | Strip unnecessary comments via a fresh subagent reviewer, fix accepted findings at root cause, and encode claimed constraints. |
| [`/strict-ts`](./skills/strict-ts/SKILL.md) | Apply type-system discipline directly to `.ts` and `.tsx` code (auto-scoped via `paths`). |
| [`/send-it`](./skills/send-it/SKILL.md) | Design a rigorous, auditable playbook when no bundled playbook fits. |
| [`/prove-it`](./skills/prove-it/SKILL.md) | Keep a reviewable append-only TSV decision trail for long or unattended runs. |
| [`/make-verifier`](./skills/make-verifier/SKILL.md) | Generate a project-local `verify-<app>` skill with a feature map to prove real behavior. |
| [`/audit-verifier`](./skills/audit-verifier/SKILL.md) | Audit and update a project's verification skill and feature map against live behavior. |
| [`/unslop`](./skills/unslop/SKILL.md) | Remove AI tells from prose. |
| [`/bro`](./skills/bro/SKILL.md) | Restate the last message in plain human language with no jargon. |
| [`/grunt-speak`](./skills/grunt-speak/SKILL.md) | Ultra-terse telegraphic replies that slash output tokens while keeping code and facts verbatim. |
| [`/write-clean`](./skills/write-clean/SKILL.md) | Layered doc standard (Diátaxis + Google developer style + STE + Global English). |

</details>

## Principles

Twenty-four single-rule reference docs indexed inline by [`/dev-mode`](./skills/dev-mode/SKILL.md) and stored at `skills/dev-mode/references/principles/<name>.md` so they stay readable on demand without cluttering top-level skill registration. Steer any run mid-flight by naming one (for example: `apply prove it works` or `use subtract before you add`).

<details>
<summary>All twenty-four principles</summary>

| Principle | Group | Rule |
|---|---|---|
| [laziness-protocol](./skills/dev-mode/references/principles/laziness-protocol.md) | core | Bias toward deletion and the smallest change that solves the problem. |
| [foundational-thinking](./skills/dev-mode/references/principles/foundational-thinking.md) | core | Choose core types, data structures, and sequencing before writing logic. |
| [redesign-from-first-principles](./skills/dev-mode/references/principles/redesign-from-first-principles.md) | core | Redesign as if the requirement had been foundational from day one, instead of bolting it on. |
| [attack-the-premise](./skills/dev-mode/references/principles/attack-the-premise.md) | core | When two or more fixes sharing one premise fail the same gate, test the premise directly before writing another fix. |
| [subtract-before-you-add](./skills/dev-mode/references/principles/subtract-before-you-add.md) | core | Remove dead weight, redundant validators, and stub references first, then build on the simpler base. |
| [minimize-reader-load](./skills/dev-mode/references/principles/minimize-reader-load.md) | core | Collapse one-caller wrappers, shrink mutable scope, and minimize layers between question and answer. |
| [outcome-oriented-execution](./skills/dev-mode/references/principles/outcome-oriented-execution.md) | core | Converge rewrites on the target architecture instead of preserving throwaway compatibility states. |
| [experience-first](./skills/dev-mode/references/principles/experience-first.md) | core | Choose user delight over implementation convenience; ship fewer polished features over more rough ones. |
| [exhaust-the-design-space](./skills/dev-mode/references/principles/exhaust-the-design-space.md) | core | Build 2-3 competing prototypes and compare side by side before committing. |
| [build-the-lever](./skills/dev-mode/references/principles/build-the-lever.md) | core | Build the script, codemod, generator, or skill that does or proves the work instead of doing it by hand. |
| [model-the-domain](./skills/dev-mode/references/principles/model-the-domain.md) | architecture | Encode the domain in a structure instead of scattered conditionals. |
| [boundary-discipline](./skills/dev-mode/references/principles/boundary-discipline.md) | architecture | Concentrate guards at system boundaries; trust internal types and keep business logic pure. |
| [type-system-discipline](./skills/dev-mode/references/principles/type-system-discipline.md) | architecture | Make illegal states unrepresentable, brand semantic primitives, parse external data at boundaries, exhaust variants. |
| [make-operations-idempotent](./skills/dev-mode/references/principles/make-operations-idempotent.md) | architecture | Converge to the same end state regardless of partial prior runs. |
| [migrate-callers-then-delete-legacy-apis](./skills/dev-mode/references/principles/migrate-callers-then-delete-legacy-apis.md) | architecture | Migrate callers and delete the old API in the same wave instead of preserving compatibility layers. |
| [separate-before-serializing-shared-state](./skills/dev-mode/references/principles/separate-before-serializing-shared-state.md) | architecture | Eliminate shared mutable state first; serialize only when one shared writer is a real invariant. |
| [prove-it-works](./skills/dev-mode/references/principles/prove-it-works.md) | verification | Verify against the real artifact (run the feature, inspect the output/diff), not a proxy or "it compiles". |
| [fix-root-causes](./skills/dev-mode/references/principles/fix-root-causes.md) | verification | Trace each symptom to the first place the system went wrong and fix it there. |
| [sequence-verifiable-units](./skills/dev-mode/references/principles/sequence-verifiable-units.md) | verification | Break work into small units that each end in a check, verify each before the next, and order commits so the sequence proves itself. |
| [test-behavior-not-implementation](./skills/dev-mode/references/principles/test-behavior-not-implementation.md) | verification | Assert observable user behavior so tests fail when behavior breaks and pass across internal refactors. |
| [explain-the-number](./skills/dev-mode/references/principles/explain-the-number.md) | verification | Identify what limits any measured number and rule out artifacts before trusting or reporting it. |
| [guard-the-context-window](./skills/dev-mode/references/principles/guard-the-context-window.md) | delegation | Route bulk reading to subagents and keep concise findings in the main thread. |
| [never-block-on-the-human](./skills/dev-mode/references/principles/never-block-on-the-human.md) | delegation | Proceed on reversible work and present the result; pause only for irreversible actions. |
| [encode-lessons-in-structure](./skills/dev-mode/references/principles/encode-lessons-in-structure.md) | meta | Encode repeated rules as a lint, type, check, or script instead of more prose. |

</details>

## Customizing

Because `./install.sh` symlinks directly to `./skills/`, any edit you make in this repository takes effect immediately across all linked harnesses:

- Edit [`skills/dev-mode/SKILL.md`](./skills/dev-mode/SKILL.md) or its [playbooks](./skills/dev-mode/playbooks/) to change defaults.
- Run [`/postmortem`](./skills/postmortem/SKILL.md) after a session to turn durable lessons into targeted skill edits.
- Run [`/prune-docs`](./skills/prune-docs/SKILL.md) to trim agent-facing markdown that stops earning its keep.

## License

MIT (see [`LICENSE`](./LICENSE)). Adapted from `pstack` by Lauren Tan.
