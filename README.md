# jstack

Portable Agent Skills for rigorous software engineering across **Claude Code**, **Antigravity**, **OpenCode**, and **Codex**.

jstack helps you trace a bug, review a change, or build a minimal viable feature with the smallest diff and narrowest permissions that solve the problem. It checks the result against your project's artifacts and tells you what it couldn't verify.

## Install

Run `./install.sh` from the repository root to copy skills in [`skills/`](./skills/) into your harness directories:

```bash
./install.sh
```

By default this creates any missing target directories and installs 34 core skills into two global targets:
- `~/.agents/skills/` (shared Agent Skills path discovered by **Codex**, **OpenCode**, and **Antigravity**)
- `~/.claude/skills/` (**Claude Code**, respects `$CLAUDE_CONFIG_DIR`)

Explicit opt-in flags cover harness-specific global paths when needed: `--antigravity` (`~/.gemini/config/skills/`), `--opencode` (`~/.config/opencode/skills/`, respects `$XDG_CONFIG_HOME`), and `--all` (all four global paths).

For project-specific tools, choose an [optional add-on](./addons/README.md). Install one profile at a time with `./install.sh --project <dir> --profile <name>`. Add-ons work independently and never install globally. `--all` selects installation paths only.

Each target tracks ownership in `.dev-skills-manifest`. Re-run the original command to refresh managed copies. A core sync also prunes retired skills and keeps current project add-ons. Use `--uninstall --profile <name>` to remove one profile or `--uninstall` to remove all managed skills in the selected targets. See the [upgrade notes](./addons/README.md) if you used an earlier combined profile.

Installs and uninstalls lock each target separately. A failure before the manifest commits triggers rollback on that target. If rollback detects a conflicting change, it leaves that change and the available backup in place. If `.dev-skills-lock` remains, check that no installer is running and inspect its recovery files before retrying.

Other options:

```bash
./install.sh --dry-run                             # preview without modifying disk
./install.sh --symlink                             # symlink skills instead of copying
./install.sh --profile core                        # same as the default
./install.sh --antigravity --opencode              # opt in to harness-specific global paths
./install.sh --all                                 # install into all four global paths
./install.sh --project /path/to/repo               # install project-locally into .agents/skills and .claude/skills
./install.sh --exclude jog-my-memory               # skip specific skills (repeatable)
./install.sh --force                               # overwrite unmanaged colliding skills and force re-copy
./install.sh --uninstall --profile core            # remove only managed core skills
./install.sh --help
```

> **Harness note:** **Claude Code** honors `paths:` auto-scoping and `disable-model-invocation: true` (hiding slash skills from auto-discovery and blocking the `Skill` tool). **OpenCode V2** keeps hidden skills available in the `@skill-id` picker and through explicit `skill` tool calls. **Antigravity** and **Codex** ignore both fields, so `dev-mode` routes to matching stack skills.

## Quick start

Invoke [`/dev-mode`](./skills/dev-mode/SKILL.md) at the start of any non-trivial task, stating the goal and how to verify it is done:

```text
/dev-mode this pr has a subtle bug where the scroll drifts every 750ms even when idle. repro first, then fix and verify.
```

```text
/dev-mode add a --json flag to this command. text output stays byte-identical. verify both.
```

In OpenCode V2, select `@dev-mode` from the composer picker. For a headless run, explicitly ask the model to load `dev-mode` with the `skill` tool and verify the load in the JSON trace. The installer registers skills without OpenCode slash-command aliases. See [setup](./docs/guide/01-setup.md#run-your-first-task).

New here or unsure which skill fits? Read the [guide](./docs/guide/README.md) or ask [`/dev-help`](./skills/dev-help/SKILL.md).

## How `/dev-mode` works

When invoked, [`/dev-mode`](./skills/dev-mode/SKILL.md):

1. Matches your task to one of twenty [playbooks](./skills/dev-mode/playbooks/) and copies its steps into your task checklist.
2. Routes to the relevant skills and applies the [engineering principles](./docs/guide/08-principles.md) as decisions come up.
3. Hands leaf delegates [`worker.md`](./skills/dev-mode/worker.md) (plus 1-2 relevant stack/principle paths), and hands delegated playbook/PR owners both `worker.md` and [`dev-mode/SKILL.md`](./skills/dev-mode/SKILL.md) (never contaminating blinded `Blind eval` candidates).
4. Uses each harness's active model by default, with lighter tiers for routine slices and diverse models/vendors when the harness supports multi-model subagents.

<details>
<summary>The twenty playbooks</summary>

| Playbook | For |
|---|---|
| [investigation](./skills/dev-mode/playbooks/investigation.md) | Read-only question: how does X work, why was Y built this way, are we sure. |
| [bug fix](./skills/dev-mode/playbooks/bug-fix.md) | Reproduce a defect when possible, trace its cause, and check the fix. |
| [perf fix](./skills/dev-mode/playbooks/perf-fix.md) | Trace a measured slowness and improve it against a baseline. |
| [hillclimb](./skills/dev-mode/playbooks/hillclimb.md) | Improve a metric against a fixed baseline, one measured change at a time. |
| [forensics](./skills/dev-mode/playbooks/forensics.md) | Read-only diagnosis of a live symptom (leak, idle-CPU spin, glitch) or a captured profiling artifact (cpuprofile, trace, spindump, heap snapshot). |
| [feature](./skills/dev-mode/playbooks/feature.md) | New or changed behavior, built from a named data shape. |
| [infra change](./skills/dev-mode/playbooks/infra-change.md) | Review infrastructure changes with local tests, generated plans, and rollback steps. |
| [refactoring](./skills/dev-mode/playbooks/refactoring.md) | Behavior-preserving change to structure or shape. |
| [prototype](./skills/dev-mode/playbooks/prototype.md) | Throwaway sketch to make a design or behavioral decision cheaply, or to settle an empirical fork by observing it. |
| [write skill](./skills/dev-mode/playbooks/write-skill.md) | Writing or editing a `SKILL.md`. |
| [blind eval](./skills/dev-mode/playbooks/blind-eval.md) | Test how a skill or prompt change affects agent behavior, blinded. |
| [babysit pr](./skills/dev-mode/playbooks/babysit-pr.md) | Check PR status or work through conflicts, review threads, and CI. |
| [ship stack](./skills/dev-mode/playbooks/ship-stack.md) | Verify a stack of PRs independently and hand off or land bottom-up. |
| [run to done](./skills/dev-mode/playbooks/run-to-done.md) | Run one unattended local task with a finish check and a time or attempt limit. |
| [pr autopilot](./skills/dev-mode/playbooks/pr-autopilot.md) | Verify a queue and hand off by default. Full mode requires an explicit merge grant for non-deploying GitHub PRs. |
| [resume work](./skills/dev-mode/playbooks/resume-work.md) | Resume or take over a prior agent's in-flight work. |
| [pause safely](./skills/dev-mode/playbooks/pause-safely.md) | Suspend in-flight work cleanly so it can be resumed later. |
| [multi-phase plan](./skills/dev-mode/playbooks/multi-phase-plan.md) | Work that spans phases or stacked PRs. |
| [worktree cleanup](./skills/dev-mode/playbooks/worktree-cleanup.md) | Reclaim disk by pruning merged or abandoned worktrees and build caches, safety-gated. |
| [open pr](./skills/dev-mode/playbooks/open-pr.md) | Prepare a focused PR with verification evidence and publish when authorized. |

</details>

## Skills

`/dev-mode` invokes most of these automatically when a playbook step triggers them. Call any skill directly when you want it on its own:

<details>
<summary>All 34 core skills</summary>

| Skill | Use it when |
|---|---|
| [`/dev-mode`](./skills/dev-mode/SKILL.md) | Default entry point for any non-trivial task. |
| [`/dev-help`](./skills/dev-help/SKILL.md) | Unsure which skill, playbook, or principle fits. |
| [`/sharpen-prompt`](./skills/sharpen-prompt/SKILL.md) | Make a prompt deeper, not bigger, before sending it. |
| [`/sound-smart`](./skills/sound-smart/SKILL.md) | Learn the expert vocabulary and neighboring-field terms for what you are building, then rewrite your description with them. |
| [`/interrogate`](./skills/interrogate/SKILL.md) | Relentlessly interview you in frontier rounds until every branch of a plan or design is settled. |
| [`/code-recon`](./skills/code-recon/SKILL.md) | Walkthrough of how a subsystem works. |
| [`/why`](./skills/why/SKILL.md) | Trace a decision through Git history, PRs, and issue records. |
| [`/jog-my-memory`](./skills/jog-my-memory/SKILL.md) | Rebuild recent context on a topic from session history, live state, and shared records. |
| [`/sitrep`](./skills/sitrep/SKILL.md) | Summarize what changed since your last message with every waiting decision actionable from the reply alone. |
| [`/blast-radius`](./skills/blast-radius/SKILL.md) | Trace what a change could break elsewhere and check the assumptions behind it. |
| [`/architect`](./skills/architect/SKILL.md) | Settle caller usage, types, and module shape before writing boundary-crossing code. |
| [`/war-game`](./skills/war-game/SKILL.md) | Run N parallel candidates on the same task, pick a base, and graft the strongest parts of the losers. |
| [`/fan-out`](./skills/fan-out/SKILL.md) | Fan out N parallel workers across independent slices or races and return one report. |
| [`/break-this`](./skills/break-this/SKILL.md) | Challenge a diff or design and distinguish reproduced failures from source-backed findings. |
| [`/postmortem`](./skills/postmortem/SKILL.md) | Mine a finished session for durable learnings and turn them into skill edits. |
| [`/mistake-proof`](./skills/mistake-proof/SKILL.md) | Eliminate recurring agent mistakes in a repo at the highest level that works (architecture, types, lints, tests, docs last). |
| [`/write-agent-file`](./skills/write-agent-file/SKILL.md) | Author or update concise, source-verified agent instruction files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, scoped rules). |
| [`/prune-rules`](./skills/prune-rules/SKILL.md) | Audit agent-facing markdown, replace enforceable rules with code/lints/tests, and prune the rest by blinded ablation. |
| [`/school-me`](./skills/school-me/SKILL.md) | Plain, diagram-backed explanation of a change or subsystem combining `/code-recon` and `/why`. |
| [`/tdd`](./skills/tdd/SKILL.md) | Fix a bug test-first when a cheap local test path exists. |
| [`/sniff-test`](./skills/sniff-test/SKILL.md) | Vet any measured speedup or regression before reporting or acting on it. |
| [`/kill-comments`](./skills/kill-comments/SKILL.md) | Strip unnecessary comments via a fresh subagent reviewer, fix accepted findings at root cause, and encode claimed constraints. |
| [`/strict-ts`](./skills/strict-ts/SKILL.md) | Apply type-system discipline directly to `.ts` and `.tsx` code (`paths:` auto-scoped in Claude Code; routed by `/dev-mode` elsewhere). |
| [`/ansible-ops`](./skills/ansible-ops/SKILL.md) | Write idempotent roles and playbooks, protect secrets, and test with local inventory. |
| [`/strict-python`](./skills/strict-python/SKILL.md) | Check Python typing, subprocess safety, error handling, and tests. |
| [`/strict-bash`](./skills/strict-bash/SKILL.md) | Check Bash quoting, traps, idempotency, portability, and lint. |
| [`/battle-plan`](./skills/battle-plan/SKILL.md) | Design a rigorous, auditable playbook when no bundled playbook fits. |
| [`/paper-trail`](./skills/paper-trail/SKILL.md) | Keep a reviewable append-only TSV decision trail for long or unattended runs. |
| [`/make-verifier`](./skills/make-verifier/SKILL.md) | Generate a project-local `verify-<app>` skill with a feature map to prove real behavior. |
| [`/audit-verifier`](./skills/audit-verifier/SKILL.md) | Check a project's verification skill and feature map against source and permitted checks. |
| [`/unslop`](./skills/unslop/SKILL.md) | Remove AI tells from prose. |
| [`/speak-human`](./skills/speak-human/SKILL.md) | Restate the last message in plain human language with no jargon. |
| [`/terse-mode`](./skills/terse-mode/SKILL.md) | Ultra-terse telegraphic replies that slash output tokens while keeping code and facts verbatim. |
| [`/clean-docs`](./skills/clean-docs/SKILL.md) | Layered doc standard (Diátaxis + Google developer style + STE + Global English). |

</details>

## Principles

[`/dev-mode`](./skills/dev-mode/SKILL.md#principles) indexes 24 principles. You can [steer a run](./docs/guide/08-principles.md) by naming one, for example: `apply Minimal Viable Product. build only the CSV path and keep access read-only on one account.`

<details>
<summary>All 24 principles</summary>

| Principle | Group | Rule |
|---|---|---|
| [minimal-viable-product](./skills/dev-mode/references/principles/minimal-viable-product.md) | core | Cut scope to the smallest end-to-end slice, defer speculative work, and keep security posture minimal. |
| [laziness-protocol](./skills/dev-mode/references/principles/laziness-protocol.md) | core | Bias toward deletion and the smallest change that solves the problem. |
| [experience-first](./skills/dev-mode/references/principles/experience-first.md) | core | Make the user's task easier, including recovery when something fails. |
| [foundational-thinking](./skills/dev-mode/references/principles/foundational-thinking.md) | core | Choose core types, data structures, and sequencing before writing logic. |
| [redesign-from-first-principles](./skills/dev-mode/references/principles/redesign-from-first-principles.md) | core | Redesign as if the requirement had been foundational from day one, instead of bolting it on. |
| [attack-the-premise](./skills/dev-mode/references/principles/attack-the-premise.md) | core | When two or more fixes sharing one premise fail the same gate, test the premise directly before writing another fix. |
| [subtract-before-you-add](./skills/dev-mode/references/principles/subtract-before-you-add.md) | core | Remove dead weight, redundant validators, and stub references first, then build on the simpler base. |
| [minimize-reader-load](./skills/dev-mode/references/principles/minimize-reader-load.md) | core | Collapse one-caller wrappers, shrink mutable scope, and minimize layers between question and answer. |
| [outcome-oriented-execution](./skills/dev-mode/references/principles/outcome-oriented-execution.md) | core | Converge rewrites on the target architecture instead of preserving throwaway compatibility states. |
| [build-the-lever](./skills/dev-mode/references/principles/build-the-lever.md) | core | Build the smallest script, codemod, or check for repetitive sweeps or rerunnable verification instead of doing it by hand. |
| [model-the-domain](./skills/dev-mode/references/principles/model-the-domain.md) | architecture | Encode the domain in a structure instead of scattered conditionals. |
| [type-system-discipline](./skills/dev-mode/references/principles/type-system-discipline.md) | architecture | Make illegal states unrepresentable, brand semantic primitives, guard and parse external data at system boundaries, exhaust variants, and keep internal business logic pure. |
| [least-privilege](./skills/dev-mode/references/principles/least-privilege.md) | architecture | Default to deny-all permissions, exact resources, minimum accounts and credentials, and closed-by-default boundaries. |
| [make-operations-idempotent](./skills/dev-mode/references/principles/make-operations-idempotent.md) | architecture | Converge to the same end state regardless of partial prior runs. |
| [migrate-callers-then-delete-legacy-apis](./skills/dev-mode/references/principles/migrate-callers-then-delete-legacy-apis.md) | architecture | Migrate internal callers together. Use phases for persistent data or external consumers. |
| [separate-before-serializing-shared-state](./skills/dev-mode/references/principles/separate-before-serializing-shared-state.md) | architecture | Eliminate shared mutable state first; serialize only when one shared writer is a real invariant. |
| [prove-it-works](./skills/dev-mode/references/principles/prove-it-works.md) | verification | Match the claim to observable evidence and report what remains unverified. |
| [fix-root-causes](./skills/dev-mode/references/principles/fix-root-causes.md) | verification | Trace each symptom to the first place the system went wrong and fix it there. |
| [sequence-verifiable-units](./skills/dev-mode/references/principles/sequence-verifiable-units.md) | verification | Break work into small units that each end in a check, verify each before the next, and order commits so the sequence proves itself. |
| [test-behavior-not-implementation](./skills/dev-mode/references/principles/test-behavior-not-implementation.md) | verification | Assert observable user behavior so tests fail when behavior breaks and pass across internal refactors. |
| [explain-the-number](./skills/dev-mode/references/principles/explain-the-number.md) | verification | Identify what limits any measured number and rule out artifacts before trusting or reporting it. |
| [guard-the-context-window](./skills/dev-mode/references/principles/guard-the-context-window.md) | delegation | Route bulk reading to subagents and keep concise findings in the main thread. |
| [never-block-on-the-human](./skills/dev-mode/references/principles/never-block-on-the-human.md) | delegation | Proceed on authorized reversible work and report anything that needs a decision. |
| [encode-lessons-in-structure](./skills/dev-mode/references/principles/encode-lessons-in-structure.md) | meta | Encode repeated rules as a lint, type, check, or script instead of more prose. |

</details>

## Customizing

Edit skills in this repository and re-run the original install command to sync updates (or install with `--symlink` so edits take effect immediately):

- Edit [`skills/dev-mode/SKILL.md`](./skills/dev-mode/SKILL.md) or its [playbooks](./skills/dev-mode/playbooks/) to change defaults.
- Run [`/postmortem`](./skills/postmortem/SKILL.md) after a session to turn durable lessons into targeted skill edits.
- Run [`/prune-rules`](./skills/prune-rules/SKILL.md) to trim agent-facing markdown that stops earning its keep.

## Verify repo changes

```bash
./scripts/validate-repo.sh
python3 scripts/test-behavior.py -v
```

The validator checks skill metadata, links, indexes, and executable shell scripts. It runs ShellCheck when installed. The behavioral suite uses local temporary fixtures for installation, worktrees, session boundaries, and decision logs. Install `jq` for session parsing and simulated forge checks. Neither command needs a model connection or cloud credentials.

## License

MIT (see [`LICENSE`](./LICENSE)). Adapted from work by Lauren Tan.
