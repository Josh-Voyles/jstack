# Set up jstack

In this page you install the skills into your coding agents and run your first task.

## Install into your harnesses

From the repository root, run:

```bash
./install.sh
```

By default, `install.sh` creates any missing target directories and copies 33 core skills into two global targets:
- `~/.agents/skills/` (shared Agent Skills path discovered by **Codex**, **OpenCode**, and **Antigravity**).
- `~/.claude/skills/` (**Claude Code**, respects `$CLAUDE_CONFIG_DIR`).

Use `--antigravity` for `~/.gemini/config/skills/` or `--opencode` for `~/.config/opencode/skills/` (respects `$XDG_CONFIG_HOME`). `--all` selects all four paths. It doesn't enable extra profiles.

Re-run the original command after updating jstack. Each target's `.dev-skills-manifest` tracks ownership. The installer replaces managed copies, so edit the source files or install with `--symlink` for live updates. Preview changes with `--dry-run`.

## Install for one project

Run `./install.sh --project /path/to/repo` for a local copy of core. The defaults are `.agents/skills/` and `.claude/skills/` in that project. Use `--opencode` to select `.opencode/skills/` instead.

If you need a project-specific workflow, choose a [profile from the add-on catalog](../../addons/README.md). It works on its own or alongside a global core install.

- Add or refresh one profile with `./install.sh --project <repo> --profile <name>`. Repeat for each profile you need.
- Remove just that profile with `./install.sh --project <repo> --uninstall --profile <name>`. Omitting `--profile` removes all managed skills from the selected targets.
- When upgrading from a combined install, [refresh core first](../../addons/README.md) to remove retired skills. Check the preview for any local edits you want to keep.

## Models and token cost

Each harness uses its own active model configuration, with no separate model-routing config file to maintain. Subagent fan-outs (`/war-game`, `/fan-out`, `/break-this`) spend extra tokens because they spawn parallel workers. To keep costs down:

- Ask for fewer candidates or slices on routine tasks.
- Let your harness route mechanical bulk slices to a lighter model tier when supported.
- Save `/dev-mode` for work that needs rigor. A small, obvious edit doesn't.

## Add a project verification skill (optional)

Start with the project's existing checks. If agents keep improvising the same manual steps, use [`/make-verifier`](../../skills/make-verifier/SKILL.md) to capture them in a [project verification skill](./06-verify-and-ship.md#create-a-project-verification-skill).

## Run your first task

Pick something real but small, and describe it the way you'd describe it to a colleague:

```text
/dev-mode add a --json flag to this command. text output stays byte-identical. verify both.
```

The examples use `/skill` on harnesses that register skill commands. In OpenCode V2, select `@dev-mode` in the [composer picker](https://opencode.ai/docs/skills#loading), then type the task. With `opencode run`, ask it to load `dev-mode` using the `skill` tool and check `--format json` for the actual tool call. A bare `@dev-mode` in headless prompt text can produce an answer without loading the skill.

Watch the task checklist. Its first items come from the matched playbook (Feature for this prompt). Start each new task by loading `dev-mode`, or say `new task` mid-chat to match a fresh playbook.

Next: [Route work through `/dev-mode`](./02-dev-mode.md).
