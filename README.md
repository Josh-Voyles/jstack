# dev-skills

Portable Agent Skills for rigorous software engineering across **Claude Code**, **Antigravity**, **OpenCode**, and **Codex**.

The goal is not to maximize lines of code. It is to go deep first, verify against the real artifact, and keep diffs small enough to parallelize with confidence.

## Install

Run `./install.sh` from the repository root to copy skills in [`skills/`](./skills/) into your harness directories:

```bash
./install.sh
```

By default this creates any missing target directories and installs all 36 skills into two global targets:
- `~/.agents/skills/` (shared Agent Skills path discovered by **Codex**, **OpenCode**, and **Antigravity**)
- `~/.claude/skills/` (**Claude Code**, respects `$CLAUDE_CONFIG_DIR`)

Explicit opt-in flags cover harness-specific global paths when needed: `--antigravity` (`~/.gemini/config/skills/`), `--opencode` (`~/.config/opencode/skills/`, respects `$XDG_CONFIG_HOME`), and `--all` (all four global paths).

Each target tracks installed skills in `.dev-skills-manifest`. After pulling or editing this repo, re-run `./install.sh` to overwrite changed skills and prune removed ones without touching skills from other repositories. `--profile core` prunes previously managed AWS/GovCloud/SAP skills on downgrade, `--profile aws-sap` adds or updates the 4 AWS/GovCloud/SAP skills without pruning existing managed core skills, and `--uninstall --profile <name>` removes only that profile. Pass `--symlink` if you prefer live symlinks instead of copies.

Installs and uninstalls lock each target separately. A failure before the manifest commits triggers rollback on that target. If rollback detects a conflicting change, it leaves that change and the available backup in place. If `.dev-skills-lock` remains, check that no installer is running and inspect its recovery files before retrying.

Other options:

```bash
./install.sh --dry-run                             # preview without modifying disk
./install.sh --symlink                             # symlink skills instead of copying
./install.sh --profile core                        # 32 core skills (prunes managed aws-sap skills)
./install.sh --profile aws-sap                     # add/update the 4 AWS/GovCloud/SAP skills without pruning core
./install.sh --profile aws-sap --project /repo     # add the 4 AWS/GovCloud/SAP skills to one repo only
./install.sh --antigravity --opencode              # opt in to harness-specific global paths
./install.sh --all                                 # install into all four global paths
./install.sh --project /path/to/repo               # install project-locally into .agents/skills and .claude/skills
./install.sh --exclude jog-my-memory               # skip specific skills (repeatable)
./install.sh --force                               # overwrite unmanaged colliding skills and force re-copy
./install.sh --uninstall --profile aws-sap         # remove only managed aws-sap skills (omit --profile for all)
./install.sh --help
```

> **Harness note:** **Claude Code** honors `paths:` auto-scoping and `disable-model-invocation: true` (hiding slash skills from auto-discovery and blocking the `Skill` tool). **OpenCode V2** keeps hidden skills available in the `@skill-id` picker and through explicit `skill` tool calls. **Antigravity** and **Codex** ignore both fields, so `dev-mode` routes to matching stack skills. Use `--profile core` to keep the always-on catalog lean.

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
2. Routes to the other skills as steps need them (`why`, `architect`, `war-game`, `fan-out`, `break-this`, `unslop`, `kill-comments`, `clean-docs`, `tdd`, the stack guardrail skills, and the 21 principles).
3. Hands leaf delegates [`worker.md`](./skills/dev-mode/worker.md) (plus 1-2 relevant stack/principle paths), and hands delegated playbook/PR owners both `worker.md` and [`dev-mode/SKILL.md`](./skills/dev-mode/SKILL.md) (never contaminating blinded `Blind eval` candidates).
4. Uses each harness's active model by default, with lighter tiers for routine slices and diverse models/vendors when the harness supports multi-model subagents.

<details>
<summary>The twenty playbooks</summary>

| Playbook | For |
|---|---|
| [investigation](./skills/dev-mode/playbooks/investigation.md) | Read-only question: how does X work, why was Y built this way, are we sure. |
| [bug fix](./skills/dev-mode/playbooks/bug-fix.md) | Reproduce a defect, root-cause it, and fix with runtime evidence. |
| [perf fix](./skills/dev-mode/playbooks/perf-fix.md) | Trace a measured slowness and improve it against a baseline. |
| [hillclimb](./skills/dev-mode/playbooks/hillclimb.md) | Sustained, scientific improvement of one metric against a target, looping hypotheses with before/after measurement and one commit per accepted win. |
| [forensics](./skills/dev-mode/playbooks/forensics.md) | Read-only diagnosis of a live symptom (leak, idle-CPU spin, glitch) or a captured profiling artifact (cpuprofile, trace, spindump, heap snapshot). |
| [feature](./skills/dev-mode/playbooks/feature.md) | New or changed behavior, built from a named data shape. |
| [infra change](./skills/dev-mode/playbooks/infra-change.md) | AWS CDK, Ansible, SSM, IAM/networking, or SAP infrastructure changes with offline gates and mandatory operator pause before live execution. |
| [refactoring](./skills/dev-mode/playbooks/refactoring.md) | Behavior-preserving change to structure or shape. |
| [prototype](./skills/dev-mode/playbooks/prototype.md) | Throwaway sketch to make a design or behavioral decision cheaply, or to settle an empirical fork by observing it. |
| [write skill](./skills/dev-mode/playbooks/write-skill.md) | Writing or editing a `SKILL.md`. |
| [blind eval](./skills/dev-mode/playbooks/blind-eval.md) | Test how a skill or prompt change affects agent behavior, blinded. |
| [babysit pr](./skills/dev-mode/playbooks/babysit-pr.md) | Drive a CR or PR to merge-ready: conflicts, review threads, CI. |
| [ship stack](./skills/dev-mode/playbooks/ship-stack.md) | Independently verify a green stack and land (or hand off for operator ship on `code.amazon.com`) bottom-up. |
| [run to done](./skills/dev-mode/playbooks/run-to-done.md) | Drive a single unattended task to a checkable finish condition without stopping. |
| [pr autopilot](./skills/dev-mode/playbooks/pr-autopilot.md) | Run a queue of CRs/PRs with one owner each and independent swarm verification (`stack` verify/no-merge default for `code.amazon.com` and AWS/SAP; explicit GitHub merge-grant `full` opt-in). |
| [resume work](./skills/dev-mode/playbooks/resume-work.md) | Resume or take over a prior agent's in-flight work. |
| [pause safely](./skills/dev-mode/playbooks/pause-safely.md) | Suspend in-flight work cleanly so it can be resumed later. |
| [multi-phase plan](./skills/dev-mode/playbooks/multi-phase-plan.md) | Work that spans phases or stacked PRs. |
| [worktree cleanup](./skills/dev-mode/playbooks/worktree-cleanup.md) | Reclaim disk by pruning merged or abandoned worktrees and build caches, safety-gated. |
| [open pr](./skills/dev-mode/playbooks/open-pr.md) | Open a CR (`cr` on `code.amazon.com`) or PR (`gh` on GitHub) from small ordered commits with a conventional commits title and a briefing-style body. |

</details>

## Skills

`/dev-mode` invokes most of these automatically when a playbook step triggers them. Call any skill directly when you want it on its own:

<details>
<summary>All 36 skills</summary>

| Skill | Use it when |
|---|---|
| [`/dev-mode`](./skills/dev-mode/SKILL.md) | Default entry point for any non-trivial task. |
| [`/dev-help`](./skills/dev-help/SKILL.md) | Unsure which skill, playbook, or principle fits. |
| [`/sharpen-prompt`](./skills/sharpen-prompt/SKILL.md) | Make a prompt deeper, not bigger, before sending it. |
| [`/sound-smart`](./skills/sound-smart/SKILL.md) | Learn the expert vocabulary and neighboring-field terms for what you are building, then rewrite your description with them. |
| [`/interrogate`](./skills/interrogate/SKILL.md) | Relentlessly interview you in frontier rounds until every branch of a plan or design is settled. |
| [`/code-recon`](./skills/code-recon/SKILL.md) | Walkthrough of how a subsystem works. |
| [`/why`](./skills/why/SKILL.md) | Understand why something was built this way from git/CR/PR history and records. |
| [`/jog-my-memory`](./skills/jog-my-memory/SKILL.md) | Rebuild recent context on a topic from session history, live state, and shared records. |
| [`/sitrep`](./skills/sitrep/SKILL.md) | Summarize what changed since your last message with every waiting decision actionable from the reply alone. |
| [`/blast-radius`](./skills/blast-radius/SKILL.md) | Find what a small change could break elsewhere and prove safety by running code. |
| [`/architect`](./skills/architect/SKILL.md) | Settle caller usage, types, and module shape before writing boundary-crossing code. |
| [`/war-game`](./skills/war-game/SKILL.md) | Run N parallel candidates on the same task, pick a base, and graft the strongest parts of the losers. |
| [`/fan-out`](./skills/fan-out/SKILL.md) | Fan out N parallel workers across independent slices or races and return one report. |
| [`/break-this`](./skills/break-this/SKILL.md) | Adversarial review of a diff or design where only findings proven by a run survive. |
| [`/postmortem`](./skills/postmortem/SKILL.md) | Mine a finished session for durable learnings and turn them into skill edits. |
| [`/mistake-proof`](./skills/mistake-proof/SKILL.md) | Eliminate recurring agent mistakes in a repo at the highest level that works (architecture, types, lints, tests, docs last). |
| [`/prune-rules`](./skills/prune-rules/SKILL.md) | Audit agent-facing markdown, replace enforceable rules with code/lints/tests, and prune the rest by blinded ablation. |
| [`/school-me`](./skills/school-me/SKILL.md) | Plain, diagram-backed explanation of a change or subsystem combining `/code-recon` and `/why`. |
| [`/tdd`](./skills/tdd/SKILL.md) | Fix a bug test-first when a cheap local test path exists. |
| [`/sniff-test`](./skills/sniff-test/SKILL.md) | Vet any measured speedup or regression before reporting or acting on it. |
| [`/kill-comments`](./skills/kill-comments/SKILL.md) | Strip unnecessary comments via a fresh subagent reviewer, fix accepted findings at root cause, and encode claimed constraints. |
| [`/strict-ts`](./skills/strict-ts/SKILL.md) | Apply type-system discipline directly to `.ts` and `.tsx` code (`paths:` auto-scoped in Claude Code; routed by `/dev-mode` elsewhere). |
| [`/cdk-govcloud`](./skills/cdk-govcloud/SKILL.md) | TypeScript AWS CDK guardrails for GovCloud (`aws-us-gov`), stateful logical IDs, KMS/IMDSv2, no-lookup synth and saved-template comparisons offline, and separately authorized reads of deployed state (`paths:` auto-scoped in Claude Code; routed by `/dev-mode` elsewhere). |
| [`/ansible-ops`](./skills/ansible-ops/SKILL.md) | Idempotent, check-mode-safe Ansible rules for RHEL/SLES, AWS GovCloud, and SAP HA clusters (`paths:` auto-scoped in Claude Code; routed by `/dev-mode` elsewhere). |
| [`/aws-ssm`](./skills/aws-ssm/SKILL.md) | Safe authoring, targeting, and blast-radius controls for SSM Automation and Run Command documents (`paths:` auto-scoped in Claude Code; routed by `/dev-mode` elsewhere). |
| [`/strict-python`](./skills/strict-python/SKILL.md) | Production Python and `boto3` automation discipline: typing, `ClientError`, paginators, waiters, GovCloud safety (`paths:` auto-scoped in Claude Code; routed by `/dev-mode` elsewhere). |
| [`/strict-bash`](./skills/strict-bash/SKILL.md) | Production Bash standards for Linux/RHEL/SLES, AWS CLI, and SAP automation: strict mode, traps, idempotency, `shellcheck` (`paths:` auto-scoped in Claude Code; routed by `/dev-mode` elsewhere). |
| [`/sap-govcloud`](./skills/sap-govcloud/SKILL.md) | Operational, compliance, and HA guardrails for SAP HANA/NetWeaver workloads on AWS GovCloud (`aws-us-gov`, Pacemaker/STONITH/HSR, Backint, STIG). |
| [`/battle-plan`](./skills/battle-plan/SKILL.md) | Design a rigorous, auditable playbook when no bundled playbook fits. |
| [`/paper-trail`](./skills/paper-trail/SKILL.md) | Keep a reviewable append-only TSV decision trail for long or unattended runs. |
| [`/make-verifier`](./skills/make-verifier/SKILL.md) | Generate a project-local `verify-<app>` skill with a feature map to prove real behavior. |
| [`/audit-verifier`](./skills/audit-verifier/SKILL.md) | Audit and update a project's verification skill and feature map against live behavior. |
| [`/unslop`](./skills/unslop/SKILL.md) | Remove AI tells from prose. |
| [`/speak-human`](./skills/speak-human/SKILL.md) | Restate the last message in plain human language with no jargon. |
| [`/terse-mode`](./skills/terse-mode/SKILL.md) | Ultra-terse telegraphic replies that slash output tokens while keeping code and facts verbatim. |
| [`/clean-docs`](./skills/clean-docs/SKILL.md) | Layered doc standard (Diátaxis + Google developer style + STE + Global English). |

</details>

## Principles

Twenty-one single-rule reference docs indexed inline by [`/dev-mode`](./skills/dev-mode/SKILL.md) and stored at `skills/dev-mode/references/principles/<name>.md` so they stay readable on demand without cluttering top-level skill registration. Steer any run mid-flight by naming one (for example: `apply prove it works` or `use subtract before you add`).

<details>
<summary>All twenty-one principles</summary>

| Principle | Group | Rule |
|---|---|---|
| [laziness-protocol](./skills/dev-mode/references/principles/laziness-protocol.md) | core | Bias toward deletion and the smallest change that solves the problem. |
| [foundational-thinking](./skills/dev-mode/references/principles/foundational-thinking.md) | core | Choose core types, data structures, and sequencing before writing logic. |
| [redesign-from-first-principles](./skills/dev-mode/references/principles/redesign-from-first-principles.md) | core | Redesign as if the requirement had been foundational from day one, instead of bolting it on. |
| [attack-the-premise](./skills/dev-mode/references/principles/attack-the-premise.md) | core | When two or more fixes sharing one premise fail the same gate, test the premise directly before writing another fix. |
| [subtract-before-you-add](./skills/dev-mode/references/principles/subtract-before-you-add.md) | core | Remove dead weight, redundant validators, and stub references first, then build on the simpler base. |
| [minimize-reader-load](./skills/dev-mode/references/principles/minimize-reader-load.md) | core | Collapse one-caller wrappers, shrink mutable scope, and minimize layers between question and answer. |
| [outcome-oriented-execution](./skills/dev-mode/references/principles/outcome-oriented-execution.md) | core | Converge rewrites on the target architecture instead of preserving throwaway compatibility states. |
| [build-the-lever](./skills/dev-mode/references/principles/build-the-lever.md) | core | Build the smallest script, codemod, or check for repetitive sweeps or rerunnable verification instead of doing it by hand. |
| [model-the-domain](./skills/dev-mode/references/principles/model-the-domain.md) | architecture | Encode the domain in a structure instead of scattered conditionals. |
| [type-system-discipline](./skills/dev-mode/references/principles/type-system-discipline.md) | architecture | Make illegal states unrepresentable, brand semantic primitives, guard and parse external data at system boundaries, exhaust variants, and keep internal business logic pure. |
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

Edit skills in this repository and re-run `./install.sh` to sync updates across all configured harnesses (or install with `./install.sh --symlink` so edits take effect immediately):

- Edit [`skills/dev-mode/SKILL.md`](./skills/dev-mode/SKILL.md) or its [playbooks](./skills/dev-mode/playbooks/) to change defaults.
- Run [`/postmortem`](./skills/postmortem/SKILL.md) after a session to turn durable lessons into targeted skill edits.
- Run [`/prune-rules`](./skills/prune-rules/SKILL.md) to trim agent-facing markdown that stops earning its keep.

## Verify repo changes

```bash
./scripts/validate-repo.sh --strict
python3 scripts/test-behavior.py -v
```

The behavioral suite uses temporary Git, installer, and session fixtures. Install `jq` to exercise OpenCode session parsing, the jq-only fallback, and optional forge evidence. For an opt-in OpenCode V2 smoke test using your configured model connection, run:

```bash
PSTACK_OPENCODE_SMOKE_MODEL=openai/gpt-6.2-sol python3 scripts/test-behavior.py -v
```

That test sends a synthetic PR snapshot. It checks that the model loaded the installed skill, read the Babysit PR playbook, and reported the blocker without attempting edits or publication.

## License

MIT (see [`LICENSE`](./LICENSE)). Adapted from `pstack` by Lauren Tan.
