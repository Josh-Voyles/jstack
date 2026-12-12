# Set up dev-skills

In this page you install the skills into your coding agents and run your first task.

## Install into your harnesses

From the repository root, run:

```bash
./install.sh
```

By default, `install.sh` creates any missing target directories and copies all 36 skills into two global targets:
- `~/.agents/skills/` (shared Agent Skills path discovered by **Codex**, **OpenCode**, and **Antigravity**).
- `~/.claude/skills/` (**Claude Code**, respects `$CLAUDE_CONFIG_DIR`).

Explicit opt-in flags cover harness-specific global paths when needed: `--antigravity` writes `~/.gemini/config/skills/` (available if Antigravity ever restricts global discovery strictly to its Gemini config directory), `--opencode` writes `~/.config/opencode/skills/` (respects `$XDG_CONFIG_HOME`), and `--all` installs into all four global paths.

When you update this repository later, re-run `./install.sh`. A per-target `.dev-skills-manifest` tracks what this repo installed, so updates overwrite modified skills and prune removed ones without touching skills owned by other repositories. Pass `--symlink` if you prefer live symlinks instead of copies.

Profile and project-local installs:
- `./install.sh --profile core` installs the 32 general-purpose skills and prunes any previously managed AWS/GovCloud/SAP skills on downgrade.
- `./install.sh --profile aws-sap` adds or updates the 4 AWS/GovCloud/SAP infra skills (`ansible-ops`, `aws-ssm`, `cdk-govcloud`, `sap-govcloud`) without pruning existing managed core skills (keeping the union in `.dev-skills-manifest`). Combine with `--project /path/to/repo` to add those 4 infra skills to a single repo while keeping your global install on `core`.
- `./install.sh --uninstall --profile <name>` removes only that profile's managed skills and updates `.dev-skills-manifest` for the remaining ones (omit `--profile` to uninstall all skills managed by this repo).
- `./install.sh --project /path/to/repo` installs project-locally into `<repo>/.agents/skills/` and `<repo>/.claude/skills/` by default. Avoid `--project /path/to/repo --all` unless you specifically need `<repo>/.opencode/skills/` as well, because OpenCode and Antigravity already discover `<repo>/.agents/skills/` and `--project --all` creates triple copies across the repo.

## Coexisting with other global skills

- **Official AWS skills (`~/.agents/skills/aws-*`):** Official global AWS skills supply AWS service mechanics and SDK/CLI patterns. In AWS, GovCloud, and SAP work, `pstack_mod` ([`safety-gates.md`](../../skills/dev-mode/references/safety-gates.md)) overrides partition (`aws-us-gov`), FIPS endpoints, `cdk.context.json` and CUI hygiene, CloudFormation `AWSToolsMetrics` telemetry markers, `/tmp` wire logs (use private `chmod 700` dirs), `aws sts get-caller-identity` + `aws configure list` prechecks, and Always-Pause gates.
- **Ambient prose skills and competing plugins:** Personal prose or humanization skills (such as `ai-output-humanization` or personal voice skills) and competing workflow or review plugins can auto-load in OpenCode during coding sessions. Set `metadata.opencode/autoinvoke: false` (or `disable-model-invocation: true`) on personal prose skills so they load only on explicit request. In engineering tasks, `/dev-mode`, `/unslop`, `/clean-docs`, and `/kill-comments` override ambient prose styles and competing review plugins.

## Models and token cost

Each harness uses its own active model configuration, with no separate model-routing config file to maintain. Subagent fan-outs (`/war-game`, `/fan-out`, `/break-this`) spend extra tokens because they spawn parallel workers. To keep costs down:

- Ask for fewer candidates or slices on routine tasks.
- Let your harness route mechanical bulk slices to a lighter model tier when supported.
- Save `/dev-mode` for work that needs rigor. A small, obvious edit doesn't.

## Add a project verification skill (optional)

Before running larger tasks in a repo, give agents a scripted way to prove real behavior:

- Run [`/make-verifier`](../../skills/make-verifier/SKILL.md) to generate the canonical `.agents/skills/verify-<app>/` skill (plus a relative `.claude/skills/verify-<app>` symlink when Claude Code is used), a project-local skill that launches, drives, and verifies your app or IaC stack end to end. An agent that can check its own work keeps going until the check passes instead of handing unchecked work back to you. [Verify and ship](./06-verify-and-ship.md#create-a-project-verification-skill) covers it in depth.

## Run your first task

Pick something real but small, and describe it the way you'd describe it to a colleague:

```text
/dev-mode add a --json flag to this command. text output stays byte-identical. verify both.
```

The examples use `/skill` on harnesses that register skill commands. In OpenCode V2, select `@dev-mode` in the [composer picker](https://opencode.ai/docs/skills#loading), then type the task. With `opencode run`, ask it to load `dev-mode` using the `skill` tool and check `--format json` for the actual tool call. A bare `@dev-mode` in headless prompt text can produce an answer without loading the skill.

Watch the task checklist. Its first items come from the matched playbook (Feature for this prompt). Start each new task by loading `dev-mode`, or say `new task` mid-chat to match a fresh playbook.

Next: [Route work through `/dev-mode`](./02-dev-mode.md).
