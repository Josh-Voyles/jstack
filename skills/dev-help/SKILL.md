---
name: dev-help
description: "Guide users on setup, /dev-mode, and choosing the right skill, playbook, or principle. Use for /dev-help."
disable-model-invocation: true
---

# Dev help

Answer the question and give one prompt the user can send. Don't start work on a help request. If the user asks for the work itself, use [dev-mode](../dev-mode/SKILL.md). If the request is ambiguous, ask whether they want setup, skill selection, troubleshooting, or customization.

Read the relevant sibling `../<name>/SKILL.md` before recommending it. Link to the installed skill. For symlink installs, resolve the real path before linking to `docs/guide/` or `README.md` in the jstack repo. A copied install may have no guide.

## Setup & `/dev-mode`

- **Install:** `./install.sh` installs core to `~/.agents/skills/` and `~/.claude/skills/`. Run it again to update, or use `--symlink` for live links. Add a project profile with `--project <repo> --profile <name>` and remove just that profile by adding `--uninstall`. See `./install.sh --help` for targets and profiles.
- **Invocation:** Use `/dev-mode` where slash commands are supported. In OpenCode V2 select `@dev-mode` or explicitly request the `skill` tool in a headless run. Claude Code hides `disable-model-invocation: true` skills from automatic discovery. Antigravity and Codex ignore the flag.
- **Start a task:** State the goal, constraints, and finish check. `/dev-mode` selects a [playbook](../dev-mode/SKILL.md#playbooks) and loads skills as needed. See [prompting](references/prompting.md). Say `"new task"` to re-match.
- **Control cost:** Skip orchestration for obvious edits. Limit parallel attempts and use lighter models for routine reading.

## Pick a skill

- **Clarify:** `/sharpen-prompt` rewrites a request, `/sound-smart` finds precise terminology, and `/interrogate` works through unresolved decisions.
- **Understand:** `/code-recon` explains how it works, `/why` traces Git and PR history, and `/school-me` combines both. `/jog-my-memory` reconstructs earlier work. `/sitrep` summarizes this run.
- **Design and review:** `/architect` settles types and boundaries. `/war-game` compares competing attempts. `/fan-out` splits independent work. `/break-this` challenges a change. `/blast-radius` traces downstream effects.
- **Build and verify:** `/strict-ts`, `/strict-python`, `/strict-bash`, and `/ansible-ops` cover their respective files. `/tdd` adds a focused regression check. `/sniff-test` vets performance claims. `/make-verifier` creates missing project checks. `/audit-verifier` reviews existing ones.
- **Writing:** `/kill-comments` checks comments and suppressions. `/unslop` edits prose. `/clean-docs` structures technical docs. `/speak-human` restates one reply. `/terse-mode` shortens ongoing chat.
- **Long runs and maintenance:** `/battle-plan` designs a multi-part workflow. `/paper-trail` records decisions. `/postmortem` extracts lessons. `/mistake-proof` prevents recurring errors. `/write-agent-file` authors concise agent instructions. `/prune-rules` removes redundant instructions.

## Playbooks & principles

Playbooks live inside `/dev-mode`. Use intent rather than a separate slash command:

- `"update this deployment template or Ansible role"` → **Infra change**. Start locally and report blocked checks.
- `"check on PR 123"` → **Babysit PR** for a read-only status check. `"babysit this PR"` drives to merge-ready. `"land the stack"` → **Ship stack**.
- `"work on this while I'm away"` → **Run to done** for one task, **PR autopilot** for a queue. Default to local verification and handoff. Give a finish check and a time or attempt limit.
- `"take over this branch"` → **Resume work**. `"pause safely"` → **Pause safely**.
- `"turn this design into a plan"` → **Multi-phase plan**. Execution starts separately.

## Fix a run & customize

Steer a drifting run with a [principle name](../dev-mode/SKILL.md#principles). Try `"apply Minimal Viable Product; build only the CSV path now and defer extra formats"`, `"apply Least Privilege; scope the token read-only to one account"`, or `"apply Prove It Works; show me the actual output and any gaps."` For conflicting writers, use separate worktrees.

Edit the source skills and playbooks, or use `"write a skill for <workflow>"`. Run **Blind eval** when you need to compare behavior. Offer one adapted [recipe](references/recipes.md) and the relevant source file.
