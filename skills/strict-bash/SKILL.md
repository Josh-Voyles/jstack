---
name: strict-bash
description: "Production Bash standards: strict mode, safe quoting, traps, idempotency, shellcheck. Use for /strict-bash or .sh/.bash files."
paths: ["**/*.sh", "**/*.bash"]
---

# Strict Bash

Apply [**make-operations-idempotent**](../dev-mode/references/principles/make-operations-idempotent.md) and follow [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md). When SAP workloads are in scope, read [`../sap-govcloud/SKILL.md`](../sap-govcloud/SKILL.md) if installed.

## Rules

| Rule | Standard |
|---|---|
| Strict header | Start executable scripts with `#!/usr/bin/env bash` and `set -euo pipefail`. Add `IFS=$'\n\t'` only when intentional and tested with array/read loops. |
| Quote every expansion | Always quote `"$var"`, `"${arr[@]}"`, and `"$(cmd)"`. Never rely on unquoted word splitting or globbing. Use arrays for argument lists. |
| Modern Bash constructs | Prefer `[[ ... ]]` over `[ ... ]`, `printf '%s\n'` over `echo`, `$()` over backticks, and `local` + `readonly` inside functions. Avoid `eval`. |
| Safe temp files and cleanup | Create scratch files/dirs with `mktemp` / `mktemp -d` and register a single `trap cleanup EXIT` handler so interrupted runs leave no stale locks or temp files. |
| Atomic writes | Write output to a temporary file in the same filesystem and `mv` into place so partial crashes never corrupt target configs or scripts. |
| Safe path iteration | Use process substitution `while IFS= read -r -d '' f; do ...; done < <(find ... -print0)` (avoids losing variables in a subshell) or `rg -l0 | xargs -0`. Never parse `ls` output. |
| Idempotent mutations | Probe current state before modifying files, mounts, users, services, or AWS resources so running the script twice converges to the same result. |
| `--dry-run` and AWS guard | Scripts that mutate AWS or system state must support `--dry-run` without contacting live targets. For an authorized live AWS call, verify and pin the profile, account, partition, and region per [Safety Gates](../dev-mode/references/safety-gates.md#authorized-live-reads), then get explicit approval before live writes. When only displaying a local region default, `${AWS_REGION:-${AWS_DEFAULT_REGION:-$(aws configure get region 2>/dev/null || true)}}` also handles a missing config value under `set -euo pipefail`. |
| RHEL/SLES vs macOS portability | When authoring on macOS (Bash 3.2) for RHEL/SLES SAP hosts (Bash 4/5), guard both GNU vs BSD flags (`stat -c` vs `stat -f`, `sed -i`, `date -d` vs `date -r`, `readlink -f`, GNU `xargs -r`) and Bash 3.2 pitfalls: empty `"${arr[@]}"` under `set -u` (check `[[ ${#arr[@]} -gt 0 ]]`), `(( count++ ))` exiting under `set -e` when `count=0` (use `count=$((count + 1))`), and Bash 4+ builtins (`declare -A`, `mapfile`). |
| No leaked secrets | Never pass credentials or tokens on command lines (visible in `ps`), echo them under `set -x`, or write them to world-readable `/tmp` files. |
| Verification gates | Run `bash -n <script>` and `shellcheck <script>` (when installed). Never add `# shellcheck disable=...` without an inline reason why the rule is wrong here. Use `bats` (when installed) for non-trivial script logic. |
