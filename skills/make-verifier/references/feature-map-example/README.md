# Notes verification map

Maintained index for verifying user-facing behavior of Notes. Read baseline preconditions first, then run the matching feature file.

## Baseline preconditions

- Create a private per-run scratch dir (`mkdir -p "${TMPDIR:-.scratch}" && NOTES_DATA_DIR="$(mktemp -d "${TMPDIR:-.scratch}/notes-verify.XXXXXX")" && chmod 700 "$NOTES_DATA_DIR"`) and launch Notes at `http://127.0.0.1:4173` with seeded notes `Quarterly plan` and `Grocery list`.
- Put `control-notes` and `notes` on `PATH`; run `control-notes doctor` and confirm expected URL, data dir, and build revision. Never drive an instance started outside this run.

## Driving conventions

- Start from the baseline state unless a recipe states otherwise; restore seeded data after mutations and keep proof artifacts intact during cleanup.
- Prefer ARIA roles/accessible names over CSS selectors; treat commands literally; drive UI via `control-notes browser` and CLI via `control-notes cli -- <command>`.
- Capture both action and resulting state (UI: ARIA snapshot + screenshot; CLI: command, stdout, stderr, exit code; mutation: read-only second view). Tag every artifact with feature ID and entry point; report unreachable entry points explicitly.

## Features

- [Create a note](./create-note.md) covers browser and CLI creation, cancellation, persistence, and cleanup.

## IaC / CLI verifier snippet (offline)

For non-UI repos (CDK, Ansible, Bash/Python CLIs), use the same map and follow the [local offline gate](../../../dev-mode/references/safety-gates.md#local-offline).

- **Preconditions:** use a runner with egress denied and no ambient credential stores. Set `SCRATCH_ROOT` to a scoped private writable directory. For CDK, set `STACK` and `BASELINE` to the scoped stack name and the path to its saved local template.
- **Doctor:** verify offline isolation and pinned local tool versions (`cdk --version`, `ansible-lint --version`, `bats --version`).
- **Drive & Observe:** for CDK, run the real commands in a clean environment with a new private home and output directory:

```bash
OUT_DIR="$(mktemp -d "${SCRATCH_ROOT:?set the private scratch path}/iac-verify.XXXXXX")" &&
env -i PATH="$PATH" HOME="$OUT_DIR" TMPDIR="$OUT_DIR" AWS_EC2_METADATA_DISABLED=true \
  cdk synth --strict --no-lookups --output "$OUT_DIR/cdk.out" "${STACK:?set the scoped stack}" &&
test -f "${BASELINE:?set the saved template path}" &&
env -i PATH="$PATH" HOME="$OUT_DIR" TMPDIR="$OUT_DIR" AWS_EC2_METADATA_DISABLED=true \
  cdk diff --app "$OUT_DIR/cdk.out" --no-lookups --method=template --template "$BASELINE" "$STACK"
```

Missing context blocks synth; a missing baseline blocks the diff. Label external consumers you did not check as unverified. Use the same isolation for `Template.fromStack` and `cdk-nag` assertions, Ansible `--syntax-check` or Molecule idempotence (`changed=0`) with local fixtures, or `bats --formatter tap`. Keep evidence in the named artifacts path before removing the scratch directory. Protected context, templates, and reports still follow [Data hygiene](../../../dev-mode/references/safety-gates.md#data-hygiene).
