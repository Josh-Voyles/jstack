# jstack

## Verify changes

Run both checks from the repository root after edits:

```bash
./scripts/validate-repo.sh
python3 scripts/test-behavior.py -v
```

Watch for non-failing local skips of checks that `.gitea/workflows/verify.yml` enforces in CI:

- `./scripts/validate-repo.sh` prints `ShellCheck skipped (not installed)` and skips ShellCheck without failing when `shellcheck` is missing.
- `python3 scripts/test-behavior.py -v` skips the OpenCode session test and returns early from `jq`-dependent assertions when `jq` is missing.

`.gitea/workflows/verify.yml` installs only `git`, `jq`, `python3`, and `shellcheck`, with no third-party Python packages. Keep `scripts/validate-repo.sh` and `scripts/test-behavior.py` offline and runnable with the Python standard library and standard Unix tools.

## Installer safety

Do not run `./install.sh` against real `$HOME` targets unless the user explicitly asks to install or sync skills. Plain `./install.sh` mutates `~/.agents/skills` and `~/.claude/skills`, or `$CLAUDE_CONFIG_DIR/skills` when set, and updates `.dev-skills-manifest`.

Test installer changes with `python3 scripts/test-behavior.py -v`, `./install.sh --dry-run`, or `./install.sh --project <tempdir>`. Editing files in this repository does not update copied global installs until the user re-runs their original `./install.sh` command.

## Skills and docs boundaries

- Keep `skills/` portable across projects and teams. Put vendor-specific or project-specific workflows under `addons/<profile>/<skill>/`.
- Follow `skills/dev-mode/playbooks/write-skill.md` when adding or editing a skill. Link sibling skills in the same profile with relative `../<name>/SKILL.md` paths instead of a harness-specific skill tool. Add routing in `skills/dev-mode/SKILL.md` for any file-scoped `paths:` skill under `skills/`.
- `scripts/validate-repo.sh` does not check the skill list in `skills/dev-help/SKILL.md`, routing triggers in `skills/dev-mode/SKILL.md`, or prose counts in `README.md` and `docs/guide/`. When adding, removing, or renaming a core skill, playbook, or principle, update any affected entries and prose counts manually.

## Shell scripts

`install.sh` and `*.sh` files under `scripts/`, `skills/`, and `addons/` must run on both macOS (Bash 3.2, BSD `stat` and `date`) and Linux CI (`ubuntu-latest`, GNU `stat` and `date`). Follow `skills/strict-bash/SKILL.md` when editing `.sh` files.
