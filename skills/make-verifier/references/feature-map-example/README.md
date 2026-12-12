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

For a homelab reverse proxy, follow the [local offline gate](../../../dev-mode/references/safety-gates.md#local-offline).

- **Preconditions:** use synthetic hosts and private output in a disposable runner. Deny external traffic and exclude real credentials.
- **Doctor:** confirm the renderer, proxy binary, and fixture inventory are available.
- **Drive:** render the candidate configuration twice. Compare the outputs for drift and diff against the saved baseline. Run the proxy's syntax check on the candidate.
- **Observe:** verify that only the intended route changed. If a local backend is available, send a request and check which handler receives it. Otherwise report routing behavior as unverified.
- **Cleanup:** keep the redacted diff and check results. Remove only the test files and processes this run created.
