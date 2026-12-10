# Set up dev-skills

In this page you link the skills into your coding agents and run your first task.

## Install into your harnesses

From the repository root, run:

```bash
./install.sh
```

By default, `install.sh` symlinks every skill in `skills/` into:
- `~/.agents/skills/` — discovered by **Antigravity**, **OpenCode**, and **Codex**.
- `~/.claude/skills/` — discovered by **Claude Code**.

To also link `~/.gemini/config/skills/` and `~/.config/opencode/skills/`, pass `--all`. To install into a single repository instead of globally, run `./install.sh --project /path/to/repo`. Because every link points straight back to `./skills/`, any edit you make in this repo takes effect immediately.

## Models and token cost

Each harness uses its own active model configuration — there is no separate model-routing config file to maintain. Subagent fan-outs (`/war-game`, `/carpet-bomb`, `/break-this`) spend extra tokens because they spawn parallel workers. To keep costs down:

- Ask for fewer candidates or slices on routine tasks.
- Let your harness route mechanical bulk slices to a lighter model tier when supported.
- Save `/dev-mode` for work that needs rigor. A small, obvious edit doesn't.

## Add a project verification skill (optional)

Before running larger tasks in a repo, give agents a scripted way to prove real behavior:

- Run [`/make-verifier`](../../skills/make-verifier/SKILL.md) to generate `.agents/skills/verify-<app>/` (or `.claude/skills/verify-<app>/`), a project-local skill that launches, drives, and verifies your app end to end. An agent that can check its own work keeps going until the check passes instead of handing unchecked work back to you. [Verify and ship](./06-verify-and-ship.md#create-a-project-verification-skill) covers it in depth.

## Run your first task

Pick something real but small, and describe it the way you'd describe it to a colleague:

```text
/dev-mode add a --json flag to this command. text output stays byte-identical. verify both.
```

Watch the task checklist. Its first items are the matched playbook's steps copied in — the Feature playbook for this prompt. Start each new task with `/dev-mode`, or say `new task` mid-chat to re-match a fresh playbook.

Next: [Route work through `/dev-mode`](./02-dev-mode.md).
