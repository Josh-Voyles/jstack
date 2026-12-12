---
name: make-verifier
description: "Generate a project-local verify-<app> skill and feature map to prove real behavior. Use for /make-verifier."
disable-model-invocation: true
---

# Make verifier

Capture the steps another agent needs to exercise a workflow and inspect its result. Write for someone starting in a fresh checkout.

**Laziness Protocol:** if existing commands already cover the requested behavior, show how to run them and skip generating another verifier.

Follow [Safety Gates](../dev-mode/references/safety-gates.md) when generating or running a verifier. Use the local offline lane by default and keep any authorized live reads or explicitly approved live steps separate.

## 1. Interview the repo, not the user

Answer these from the codebase and only ask the user what you cannot observe:

- **Surface:** does the user interact with a CLI, library, web app, service, infrastructure definition, or automation? Pick the primary surface and note the others.
- **Run:** how does the project build, render, or start locally? Identify its documented commands, inputs, and fixtures. Record variable names only, never secret values.
- **Drive:** which existing checks can exercise that surface? Look for local runners, rendered plans, seeded inputs, and disposable emulators.
- **Observe:** what would distinguish success from a no-op? Inspect resulting state, a plan diff, command output, a response, or a screenshot.
- **Isolate:** can two instances run side by side with separate ports and private data? Keep real credentials and remote targets out of local infrastructure checks. See the [offline example](references/feature-map-example/README.md#iac--cli-verifier-snippet-offline).

If the checkout doesn't build or start as-is, identify the missing prerequisite. Continue with independent checks, such as rendering a local configuration or replaying a saved input. Keep any temporary verification fixtures separate from product code.

## 2. Generate the skill

Write the canonical skill at `.agents/skills/verify-<app>/SKILL.md` (and create the relative symlink `.claude/skills/verify-<app>` -> `../../.agents/skills/verify-<app>` when Claude Code is used) with YAML frontmatter (`name: verify-<app>` and a `description` that names the app, the surface, and when to reach for it; without frontmatter the skill never registers) and these sections, each grounded in what the interview actually found (no placeholders left):

- **Launch:** the exact command that starts the app for verification, and how to tell it's ready (a log line, a prompt). Launch must reach a usable state from an empty data dir, including any migrations and seed data. Ready means usable, not just that a process answers. A database health check can pass while its init scripts are still running. Include teardown. For a short-lived CLI or TUI there is no server to keep alive: launch means build the binary (or install deps) once, then start each drive in its own isolated PTY or tmux session. For IaC repos, check the installed local toolchain and set up the offline runner and per-run scratch directory.
- **Doctor:** one read-only check that answers "is this instance worth driving?": process up, right version/build, port owned by us, auth valid (or for IaC, local tool versions, fixtures, and offline isolation). An agent runs this first whenever anything looks off.
- **Drive:** the recipe with real selectors and commands from this repo. Prefer stable handles such as accessible names and route paths. For infrastructure and automation, compare a rendered plan with a saved baseline or rerun against a disposable fixture to check idempotency. If a secret, tool, or baseline is missing, skip only that check and explain the gap.
- **Evidence:** what to capture for a proof and where it goes. State the proof standards: exercise the real user path, not internal setters or test-only endpoints; capture the action and the resulting state, not just the final screen; verify side effects (files written, rows inserted, messages sent) alongside what's visible; mocks only where a production boundary already isolates the external system. Label any unchecked external consumers as unverified. When the safe path is a dry-run or test mode, verify what it actually skips by observing (files, network, git refs) rather than trusting its name: some dry-runs still touch the network or open a browser.
- **Cleanup:** how to tear down instances the run created. Never kill by process name; kill what you started. Cleanup removes instances and scratch state, never the evidence: proof artifacts survive the teardown, in a location the skill names.
- **Helpers:** any script the skill ships is executable and its invocation is shown in the skill body. A helper the reader has to reverse-engineer is not a helper.

## 3. Seed the feature map

Create `features/README.md` in `verify-<app>/` and one file per feature, starting with the main workflows. Include relevant entry points such as routes, CLI commands, roles, and infrastructure definitions. Follow the [feature map example](references/feature-map-example/). Each file uses `Sub-features`, `How to get to it (user POV)`, `Driving it with <harness>`, and `Gotchas` to explain how to reach the feature, exercise it, and confirm its result. Record missing preconditions instead of weakening checks. Report coverage separately for each entry point.

## 4. Prove the generated skill before handing it over

Run the instructions on one mapped feature: launch, check readiness, drive the feature, capture evidence, then clean up. Clean up failed attempts too. Confirm that the evidence survived teardown. Follow [Prove It Works](../dev-mode/references/principles/prove-it-works.md) to report what the run covered and what a fixture or emulator couldn't establish. If no feature could run, label the verifier a draft and name the smallest check needed to validate it.

## 5. Offer the maintenance loop

Point the user at `/audit-verifier` for keeping the map honest as the app changes. Suggest a cadence only if they ask.
