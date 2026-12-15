---
name: break-this
description: "Challenge a diff or design with reproducible checks and concrete source-backed failure paths. Use for /break-this."
disable-model-invocation: true
---

# Break this

Try to break a change or design. Prefer a real failing run. When execution is unavailable, trace concrete failure paths and identify the missing evidence. Follow [Safety Gates](../dev-mode/references/safety-gates.md). Report findings without applying fixes.

## Frame

The scope is what the user names. Otherwise it is the branch diff from its merge base with the base branch, through the working tree. Establish intent from the user's message, commits, and PR description.

## Set up probes

When delegation is authorized, spawn parallel adversary subagents in the background (default 3). Assign diverse models or vendors when available. Otherwise use independent subagents on the default model and note the limit. For standalone spawns, prepend `Read <abs-skills-dir>/dev-mode/worker.md before anything else.` and use real absolute paths in the brief. When delegation is forbidden or unavailable, run the same probes serially yourself.

For probes that require authorized scratch writes, create a private root with `mktemp -d` and record the exact paths. Use a new detached worktree per adversary only when Git state changes are authorized. Otherwise use a permitted plain scratch copy or stick to read-only inspection. Never reuse a pre-existing checkout or scratch path for probe output.

Pin the source HEAD and preserve the reviewed working files, including in-scope edits, deletions, and non-ignored untracked files. For a worktree copy, use the full `git diff --binary "$head"` patch from the pinned commit and enumerate untracked paths with `git ls-files --others --exclude-standard -z`. Read the source with optional index locks and filesystem monitor hooks disabled. For plain scratch, copy the in-scope files without copying `.git`. Share local dependencies only if the probes cannot write through to the source. Record the copied baseline before running probes.

Use this brief with the scope and intent:

> Challenge this change locally. Do not deploy, contact live targets, retrieve secrets, or edit the code under review. Follow `<abs-skills-dir>/dev-mode/references/safety-gates.md`.
>
> Reuse a regression test, fixture, schema check, generated plan diff, or isolated emulator. For a design, compare its proposed contract with actual consumers. Keep any repro in your assigned scratch path.
>
> For a reproduced failure, give the command, expected result, and observed result. For a blocked run, cite the exact source or artifact, input, reachable failure path, impact, missing prerequisite, and smallest confirming check. Treat unjustified wildcard grants, excess write or admin permissions, unnecessary accounts or credentials, and unintended public or cross-boundary exposure as concrete source-backed security findings per `<abs-skills-dir>/dev-mode/references/principles/least-privilege.md`. Omit speculation and style nits. No findings is a valid result.

If an adversary produces no output, proceed with N-1 and note the dropout.

## Verify

1. **Tamper check:** Before rerunning any finding, compare the code under test with the copied baseline. Use `git -c core.fsmonitor=false --no-optional-locks status` and `git diff` in a worktree or compare files directly in plain scratch. Reject any finding whose repro relies on patched production code.
2. **Rerun safe probes:** Check commands and side effects before running them against the actual artifact ([Prove It Works](../dev-mode/references/principles/prove-it-works.md)). Verify that each failure breaks the intended behavior. Merge findings with a common root cause.
3. **Check source evidence:** Independently retrace the cited path and test its assumptions against callers or artifacts. Keep concrete issues even when a required tool, secret, or environment is unavailable. Label them as source-backed, never reproduced. Report a gap without a demonstrated failure path as unverified coverage.
4. **Cleanup:** After Verify, recheck each recorded path and its contents. Remove only the exact scratch paths created for this review. For a registered worktree, confirm it is still the owned detached worktree at the pinned HEAD and contains only the copied baseline and disposable probe files. Use `git worktree remove -- "$path"` first. Use `git worktree remove --force -- "$path"` only for that verified, owned worktree when its expected disposable changes prevent ordinary removal and their deletion is authorized. Leave unexpected state in place and report it. Confirm the exact paths are gone without pruning repository registrations.

## Output

- **Intent**: the restatement.
- **Reproduced**: command, output, expected behavior, and impact.
- **Source-backed**: location, trigger, mechanism, impact, and how to confirm.
- **Unverified**: blocked checks and reasons. Distinguish missing coverage from a clean result.
- **Dropped**: briefly explain rejected claims when useful.
