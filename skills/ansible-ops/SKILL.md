---
name: ansible-ops
description: "Idempotent, check-mode-safe Ansible rules for RHEL/SLES, AWS GovCloud, and SAP HA. Use for /ansible-ops or Ansible files."
paths: ["**/ansible.cfg", "**/.ansible-lint", "**/site.yml", "**/site.yaml", "**/ansible/**/*.yml", "**/ansible/**/*.yaml", "**/playbooks/**/*.yml", "**/playbooks/**/*.yaml", "**/roles/*/tasks/*.yml", "**/roles/*/tasks/*.yaml", "**/roles/*/handlers/*.yml", "**/roles/*/defaults/*.yml", "**/roles/*/vars/*.yml", "**/roles/*/meta/*.yml", "**/roles/**/*.j2", "**/molecule/**/*.yml", "**/molecule/**/*.yaml", "**/group_vars/**", "**/host_vars/**", "**/vars/*.yml", "**/inventory/**", "**/inventories/**", "**/inventory.ini", "**/inventory.yml", "**/hosts.ini", "**/requirements.yml", "**/galaxy.yml"]
---

# Ansible operations

Apply [**make-operations-idempotent**](../dev-mode/references/principles/make-operations-idempotent.md) and follow [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md). When SAP HA/HANA cluster workloads are in scope, read [`../sap-govcloud/SKILL.md`](../sap-govcloud/SKILL.md) if installed.

## Rules

| Rule | Standard |
|---|---|
| Use FQCNs everywhere | Always write full collection names: `ansible.builtin.*`, `ansible.posix.*` (`ansible.posix.sysctl`, `ansible.posix.mount`, `ansible.posix.firewalld`, `ansible.posix.selinux`), `amazon.aws.*`, `community.aws.*`, `community.general.*` (`community.general.zypper`). Never use short module names. |
| Native modules first | Prefer idempotent native modules (`ansible.builtin.template`, `ansible.builtin.lineinfile`, `ansible.posix.sysctl`, `ansible.posix.mount`, `ansible.posix.firewalld`, `ansible.posix.selinux`, `ansible.builtin.systemd`, `ansible.builtin.dnf`, `community.general.zypper`, and `ansible.builtin.reboot`, never `shell: reboot`) over `command` or `shell`. |
| Gate `command` and `shell` | Every `command`/`shell` task must set explicit `changed_when` and `failed_when`, plus `creates`/`removes` or a prior state probe so re-runs report zero drift. Prefer `ansible.builtin.command` (or `argv:`) over `shell`. On piped `ansible.builtin.shell` tasks, set `args: { executable: /bin/bash }` and prepend `set -o pipefail`. |
| Protect secrets | Set both `no_log: true` and `diff: false` on every task or template touching passwords, SAP master/SYSTEM credentials, KMS keys, tokens, or SSM `SecureString` values. Never hardcode secrets or emit them in `debug` tasks. |
| Check-mode safe | Write tasks so `--check --diff` works accurately. Set `check_mode: false` only on strictly read-only discovery commands (`stat`, `crm_mon -1`, `rpm -q`, or `systemReplicationStatus.py` / `hdbnsutil -sr_state` run as `<sid>adm`, where checks must verify actual `ACTIVE`/sync status rather than exit code 0 alone). |
| Explicit file ownership | Always specify `owner`, `group`, and `mode` (quoted octal string like `'0640'`) on `file`, `copy`, and `template` tasks. Use `validate:` on critical configs (`visudo -cf %s`, `sshd -t -f %s`). |
| No-SSH GovCloud transport | In private GovCloud VPCs without SSH, use the `community.aws.aws_ssm` connection plugin with a KMS-encrypted staging S3 bucket (`ansible_aws_ssm_bucket_name`, `ansible_aws_ssm_region`) and explicit timeout tuning (`ansible_aws_ssm_timeout`). |
| Handlers over inline restarts | Notify handlers for service reloads/restarts instead of bouncing services unconditionally on every run. Never restart SAP or Pacemaker services automatically without explicit cluster safety checks. |
| Rolling HA safety | For Pacemaker/HANA/ASCS-ERS plays, set `serial: 1` (or explicit rolling batches), `any_errors_fatal: true`, and `max_fail_percentage: 0`. After approval for live execution, run read-only preflight checks (cluster healthy, HSR `ACTIVE` and synchronized, maintenance mode set when required, free disk space) before mutating any node. |
| Offline-first verification | Use local fixtures for `ansible-lint`, `ansible-playbook --syntax-check`, and Molecule/unit tests under the [local offline gate](../dev-mode/references/safety-gates.md#local-offline). |
| Never run live without approval | Follow [Always pause](../dev-mode/references/safety-gates.md#always-pause) before any run against a real inventory, including ad-hoc commands and `ansible-playbook --check` with or without `--diff`. Name the command, inventory, and host limit in the approval. Tasks with `check_mode: false` can still execute on targets. |
