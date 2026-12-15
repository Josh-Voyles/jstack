---
name: ansible-ops
description: "Write idempotent Ansible roles and playbooks with safe check mode and local fixtures. Use for /ansible-ops or Ansible files."
paths: ["**/ansible.cfg", "**/.ansible-lint", "**/ansible/**/*.yml", "**/ansible/**/*.yaml", "**/playbooks/**/*.yml", "**/playbooks/**/*.yaml", "**/roles/*/tasks/*.yml", "**/roles/*/tasks/*.yaml", "**/roles/*/handlers/*.yml", "**/roles/*/defaults/*.yml", "**/roles/*/vars/*.yml", "**/roles/*/meta/*.yml", "**/roles/**/*.j2", "**/molecule/**/*.yml", "**/molecule/**/*.yaml", "**/group_vars/**", "**/host_vars/**", "**/galaxy.yml"]
---

# Ansible operations

Apply [**make-operations-idempotent**](../dev-mode/references/principles/make-operations-idempotent.md), [**least-privilege**](../dev-mode/references/principles/least-privilege.md), and [Safety Gates](../dev-mode/references/safety-gates.md). Use the project's inventory, transport, and supported platforms.

## Rules

| Rule | Standard |
|---|---|
| Native modules first | Use fully qualified names such as `ansible.builtin.template`, `ansible.builtin.package`, and `ansible.builtin.service`. Prefer an idempotent module over `command` or `shell`. |
| Gate `command` and `shell` | Every `command`/`shell` task must set explicit `changed_when` and `failed_when`, plus `creates`/`removes` or a prior state probe so re-runs report zero drift. Prefer `ansible.builtin.command` (or `argv:`) over `shell`. On piped `ansible.builtin.shell` tasks, set `args: { executable: /bin/bash }` and prepend `set -o pipefail`. |
| Protect secrets | Set both `no_log: true` and `diff: false` on tasks handling credentials or private material. Never hardcode secrets or emit them in `debug` tasks. |
| Check-mode safe | Write tasks so `--check --diff` works accurately. Reserve `check_mode: false` for read-only discovery. Inspect tasks that use registered values from a step that check mode might skip. |
| Explicit file ownership | Always specify `owner`, `group`, and `mode` (quoted octal string like `'0640'`) on `file`, `copy`, and `template` tasks. Use `validate:` on critical configs (`visudo -cf %s`, `sshd -t -f %s`). |
| Least privilege | Scope `become: true` to individual tasks that require elevation instead of play-wide. Use dedicated minimal service accounts and the smallest target host group needed. |
| Handlers over inline restarts | Notify handlers only on relevant changes. For rolling updates, choose a batch size that preserves availability and stop on a failed health check. |
| Offline-first verification | Use local fixtures for `ansible-lint`, `ansible-playbook --syntax-check`, and Molecule/unit tests under the [local offline gate](../dev-mode/references/safety-gates.md#local-offline). |
| Never run live without approval | Follow [Always pause](../dev-mode/references/safety-gates.md#always-pause) before any run against a real inventory, including ad-hoc commands and `ansible-playbook --check` with or without `--diff`. Name the command, inventory, and host limit in the approval. Tasks with `check_mode: false` can still execute on targets. |
