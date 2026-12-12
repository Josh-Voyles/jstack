---
name: dev-help
description: "Guide users on setup, /dev-mode, and choosing the right skill, playbook, or principle. Use for /dev-help."
disable-model-invocation: true
---

# Dev help

Answer the user's question about these skills, hand them one prompt they can send, and link the local file the answer came from. Never start the actual work on a help question. If the message asks for work (e.g., `"use dev-mode to fix this bug"`), read [`../dev-mode/SKILL.md`](../dev-mode/SKILL.md) and execute under it.

Sibling skills live at `../<name>/SKILL.md` (read directly before quoting). If linking human guide pages (`docs/guide/*.md`) or `README.md`, resolve the realpath when this skill directory is symlinked so `../../docs/guide/` points into the `dev-skills` repo rather than `~/.agents/` or the host project; fall back cleanly to sibling `SKILL.md` files if copied or if guide docs are absent.

## Find out what they need

Infer the need from the message. If unclear, ask one multiple-choice question: *Get set up*, *Start a task with `/dev-mode`*, *Pick a skill*, *Fix a run that went wrong*, or *Customize skills*. Mention `/make-verifier` only if the question is about proving behavior and no `verify-*` harness exists.

## Setup & `/dev-mode`

- **Install:** Run `./install.sh` from the repo root (defaults to 2 targets: `~/.agents/skills/` for Codex, OpenCode, and Antigravity, plus `~/.claude/skills/` for Claude Code; opt into harness-specific paths with `--antigravity`, `--opencode`, or `--all`; re-run to update/prune, or pass `--symlink` for live symlinks). Use `--profile core` (32 general skills) or additive `--profile aws-sap` (4 AWS/GovCloud/SAP skills, e.g. with `--project <repo>`), and `--uninstall --profile <name>` for scoped removal; `--help` lists all flags.
- **Invocation:** Slash commands depend on the harness. In interactive OpenCode V2, select `@skill-id` from the picker. In `opencode run`, ask for the `skill` tool by ID and verify that it loaded in the JSON trace. Claude Code hides `disable-model-invocation: true` skills from model discovery and blocks its `Skill` tool for them; use the slash command. Antigravity and Codex ignore the flag (use `--profile core` or `--exclude` to narrow their catalog).
- **Start a task:** `/dev-mode` matches one of 20 playbooks, copies steps into the task checklist, and loads skills as needed. Leaf delegates read `worker.md` (+ 1–2 stack/principle paths); playbook/PR owners read `worker.md` + `dev-mode/SKILL.md`. Say `"new task"` mid-chat to re-match. Word prompts using [`references/prompting.md`](references/prompting.md).
- **Control cost:** Reduce fan-out counts (`/war-game`, `/fan-out`, `/break-this`), use lighter model tiers for bulk slices, and skip `/dev-mode` on trivial edits.

## Pick a skill (grouped routing index)

Default is [`/dev-mode`](../dev-mode/SKILL.md). Read a sibling `../<name>/SKILL.md` frontmatter/body before recommending it:

- **Prompting & understanding:** `/sharpen-prompt` (deepen prompt), `/sound-smart` (expert vocab), `/interrogate` (frontier-round Q&A), `/code-recon` (how code works), `/why` (git/CR/PR history), `/school-me` (plain diagrammed walkthrough), `/jog-my-memory` (recent context), `/sitrep` (catch-up + waiting calls).
- **Design, parallel & review:** `/architect` (types/boundaries), `/war-game` (N attempts -> graft best), `/fan-out` (parallel slices/race -> 1 report), `/break-this` (run-proven adversarial review), `/blast-radius` (breakage outside diff).
- **Build, verify & infra guardrails:** `/tdd` (failing-test-first bug fix), `/sniff-test` (vet perf numbers), `/kill-comments` (fresh comment/suppression strip), `/make-verifier` & `/audit-verifier` (`verify-*` harness), plus 7 domain skills (`/strict-ts`, `/cdk-govcloud`, `/ansible-ops`, `/aws-ssm`, `/strict-python`, `/strict-bash`, `/sap-govcloud`).
- **Prose & voice:** `/unslop` (cut AI tells), `/clean-docs` (docs/RFCs/READMEs), `/speak-human` (plain-English restate), `/terse-mode` (terse telegraphic replies).
- **Long runs & meta:** `/battle-plan` (custom multi-part playbook), `/paper-trail` (append-only TSV trail), `/postmortem` (session -> skill edits), `/mistake-proof` (encode recurring mistakes), `/prune-rules` (encode + blinded ablation).

**Close calls:**
- `/sharpen-prompt` (rewrite 1 prompt) vs `/sound-smart` (map plain words to domain terms) vs `/interrogate` (multi-round design Q&A); 1-turn playback is built into `/dev-mode` and [`references/prompting.md`](references/prompting.md).
- `/code-recon` (mechanics) vs `/why` (history/rationale) vs `/school-me` (blends both plainly).
- `/war-game` (same brief -> pick & graft) vs `/fan-out` (partitioned slices/race -> 1 report).
- `/break-this` (breaks the diff) vs `/blast-radius` (proves safety outside the diff).
- `/jog-my-memory` (cross-chat + shared record) vs `/sitrep` (this chat since your last message) vs `Resume work` playbook (resume 1 specific branch/chat).
- `/battle-plan` (multi-part program with no matching playbook) vs `Run to done` (1 unattended task) vs `PR autopilot` (CR/PR queue).
- `/mistake-proof` (bottom-up recurring mistakes -> code/lints) vs `/prune-rules` (top-down prose audit -> encode + blinded ablation).
- `/unslop` (cut AI tells) vs `/speak-human` (plain human restate) vs `/terse-mode` (ongoing terse fragments).

## Playbooks & principles

Playbooks live inside `/dev-mode` (`../dev-mode/playbooks/*.md`; no slash command). Direct phrases:
- `"update this cdk stack / ansible role / ssm doc"` → **Infra change** (takes precedence over Bug fix, Feature, Refactoring; offline gates + live pause).
- `"babysit this cr/pr"` or `"check on cr/pr 123"` → **Babysit PR** (stops at merge-ready; never merges/ships). `"land the stack"` → **Ship stack**.
- `"autopilot these changes"` → **PR autopilot** (`stack` verify/no-merge default; explicit GitHub merge grant enables `full` mode).
- `"take over this branch"` → **Resume work**. `"pause safely"` → **Pause safely**. `"run the blind eval playbook"` → **Blind eval**.
- `"turn this design into a plan"` → **Multi-phase plan** (writes plan only; does not implement).

Steer any run mid-flight with any of the 21 principle names (`../dev-mode/references/principles/`), e.g., `"apply prove it works; show real output."`

## Fix a run & customize

- **Drifted/faded mode or wrong task:** Re-invoke `/dev-mode` or say `"new task"`; use one-line steers in [`references/prompting.md`](references/prompting.md).
- **Parallel collisions:** Give each worker its own git worktree.
- **Unproductive overnight loop:** Supply a pass/fail predicate, not a duration (note: **Always pause** gates for AWS/live-host/SAP/deploy/CR ship still hold).
- **Green-build-only claims:** Demand the real output (`prove-it-works`).
- **Customize:** Edit `../dev-mode/SKILL.md` or playbooks directly, run `/postmortem` after a session, use `/dev-mode write a skill for <workflow>` (`Write skill`), test changes blind with `Blind eval`, and fix misbehaving skills in their own CR/PR.

## Reply

Lead with the answer, give at most one adapted prompt from [`references/recipes.md`](references/recipes.md), and link the source file. Keep it short unless the user asks for the full map.
