---
name: strict-bash
description: "Production Bash standards: strict mode, safe quoting, traps, idempotency, shellcheck. Use for /strict-bash or .sh/.bash files."
paths: ["**/*.sh", "**/*.bash"]
---

# Strict Bash

Apply [**make-operations-idempotent**](../dev-mode/references/principles/make-operations-idempotent.md) and follow [Safety Gates](../dev-mode/references/safety-gates.md).

## Rules

| Rule | Standard |
|---|---|
| Strict header | Start executable scripts with `#!/usr/bin/env bash` and `set -euo pipefail`. Add `IFS=$'\n\t'` only when intentional and tested with array/read loops. |
| Quote every expansion | Always quote `"$var"`, `"${arr[@]}"`, and `"$(cmd)"`. Never rely on unquoted word splitting or globbing. Use arrays for argument lists. |
| Modern Bash constructs | Prefer `[[ ... ]]` over `[ ... ]`, `printf '%s\n'` over `echo`, `$()` over backticks, and `local` + `readonly` inside functions. Avoid `eval`. |
| Safe temp files and cleanup | Create scratch files/dirs with `mktemp` / `mktemp -d` and register a single `trap cleanup EXIT` handler so interrupted runs leave no stale locks or temp files. |
| Atomic writes | Write output to a temporary file in the same filesystem and `mv` into place so partial crashes never corrupt target configs or scripts. |
| Safe path iteration | Use process substitution `while IFS= read -r -d '' f; do ...; done < <(find ... -print0)` (avoids losing variables in a subshell) or `rg -l0 | xargs -0`. Never parse `ls` output. |
| Idempotent mutations | Check current state before changing files, mounts, users, or services. For system changes, provide a `--dry-run` that shows the effect without contacting targets. |
| Portability | Match the supported platforms. When targeting macOS and Linux, account for GNU vs BSD flags (`stat -c` vs `stat -f`, `sed -i`, `date -d` vs `date -r`) and Bash 3.2 pitfalls: empty `"${arr[@]}"` under `set -u` (check `[[ ${#arr[@]} -gt 0 ]]`), `(( count++ ))` exiting under `set -e` when `count=0` (use `count=$((count + 1))`), and Bash 4+ builtins (`declare -A`, `mapfile`). |
| No leaked secrets | Never pass credentials or tokens on command lines (visible in `ps`), echo them under `set -x`, or write them to world-readable `/tmp` files. |
| Verification gates | Run `bash -n <script>` and `shellcheck <script>` (when installed). Never add `# shellcheck disable=...` without an inline reason why the rule is wrong here. Use `bats` (when installed) for non-trivial script logic. |
