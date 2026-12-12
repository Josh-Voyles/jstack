---
name: break-this
description: "Adversarial review of a change or design where only run-proven findings survive. Use for /break-this."
disable-model-invocation: true
---

# Break this

Adversaries try to break a change or a design. Regular findings survive only when an offline/local run proves them; strictly SEV-1 safety hazards that cannot be proved offline may enter `Unrunnable P0 Safety Hazards` only when they clear the 3-part admission bar below. Follow [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md) throughout (never execute live AWS, CDK deploy/change-set, SSM, Ansible live-host, or SAP commands). Report the findings. Do not apply fixes.

## Frame

The scope is what the user names. Otherwise it is the branch diff from its merge base with the base branch, through the working tree. Restate the user's goal and problem in your own words from the user's message, commits, and CR/PR description. Ask the user when the intent is unclear.

## Set up probes

When delegation is authorized, spawn parallel adversary subagents in the background (default 3). Assign diverse models or vendors when available. Otherwise use independent subagents on the default model and note the limit. For standalone spawns, prepend `Read <abs-skills-dir>/dev-mode/worker.md before anything else.` and use real absolute paths in the brief. When delegation is forbidden or unavailable, run the same probes serially yourself.

Create a private scratch root with `mktemp -d` and record each exact path you create. Use a new detached worktree per adversary only when Git state changes are authorized. When they are forbidden or unavailable, use an authorized plain scratch copy for offline probes, including serial reviews of Git code. With no scratch writes allowed, run only read-only probes and report any proof you could not run. Never reuse a pre-existing checkout or scratch path for probe output.

Pin the source HEAD and preserve the reviewed working files, including in-scope edits, deletions, and non-ignored untracked files. For a worktree copy, use the full `git diff --binary "$head"` patch from the pinned commit and enumerate untracked paths with `git ls-files --others --exclude-standard -z`. Read the source with optional index locks and filesystem monitor hooks disabled. For plain scratch, copy the in-scope files without copying `.git`. Share local dependencies only if the probes cannot write through to the source. Record the copied baseline before running probes.

Use this brief with the scope and intent:

> Break this change using local/offline probes only. Never execute live AWS, CDK deploy/change-set, SSM, Ansible live-host, or SAP commands (follow `<abs-skills-dir>/dev-mode/references/safety-gates.md`).
>
> Prove each finding with a run against the real code: a failing test, repro script, or offline IaC proof probe (`cdk synth --strict --no-lookups`, `Template.fromStack`, `cdk-nag`, `cfn-lint` / `cfn-guard`, `ansible-lint` / `ansible-playbook --syntax-check`, `shellcheck`, `pytest` with `botocore.stub.Stubber` / `moto`, or YAML/AST assertions). Run IaC probes with egress denied and synthetic inputs under the offline Safety Gates. For a design or plan, run an offline prototype or use a read-only probe of the current tree. Keep repros in your assigned scratch path; never edit tracked code under review.
>
> Report each finding with a title, the exact command, the output it printed, and the output the intent requires. Leave out anything you did not run (style, naming, structure, and speculative risks) unless it qualifies as a strictly SEV-1 `Unrunnable P0 Safety Hazard`, in which case you must include: (1) the exact SEV-1 impact, (2) the exact blocked command plus missing controller tool or live-only boundary proving offline-probe exhaustion, and (3) exact `file:line`, failure mechanism, and the unblock check command. No findings is a valid result.

If an adversary produces no output, proceed with N-1 and note the dropout.

## Verify

1. **Tamper check:** Before rerunning any finding, compare the code under test with the copied baseline. Use `git -c core.fsmonitor=false --no-optional-locks status` and `git diff` in a worktree or compare files directly in plain scratch. Reject any finding whose repro relies on patched production code.
2. **Rerun proofs:** Rerun each finding's command yourself against the real artifact ([**prove-it-works**](../dev-mode/references/principles/prove-it-works.md)). Keep a finding only when the output shows the failure and the failure breaks the intent; drop the rest and merge findings sharing a root cause. Keep every verified finding across all adversaries (no single winner).
3. **Gate unrunnable P0 hazards:** Admit a candidate to `Unrunnable P0 Safety Hazards` (separate from `Dropped`) only if it passes all three checks:
   1. Strictly SEV-1 irreversible/destructive, HA/Pacemaker fencing, credential/CUI leak, `0.0.0.0/0`/IAM wildcard, or wrong-partition (`arn:aws:` in GovCloud) severity.
   2. Proven offline-probe exhaustion citing the exact blocked command and missing controller tool or live-only boundary (anything provable via an offline mock, linter, synth, or unit probe is dropped if unrun).
   3. Exact `file:line`, failure mechanism, and the unblock check command.
   Demote anything failing any part of this bar to `Dropped`.
4. **Cleanup:** After Verify, recheck each recorded path and its contents. Remove only the exact scratch paths created for this review. For a registered worktree, confirm it is still the owned detached worktree at the pinned HEAD and contains only the copied baseline and disposable probe files. Use `git worktree remove -- "$path"` first. Use `git worktree remove --force -- "$path"` only for that verified, owned worktree when its expected disposable changes prevent ordinary removal and their deletion is authorized. Leave unexpected state in place and report it. Confirm the exact paths are gone without pruning repository registrations.

## Output

- **Intent**: the restatement.
- **Findings**: for each verified finding, the command, its output, how it breaks the intent, and the adversaries that found it. Say "no verified findings" when none survive.
- **Unrunnable P0 Safety Hazards**: items clearing all three admission checks (exact `file:line`, SEV-1 failure mechanism, blocked command + live-only boundary or missing tool, and unblock check command). Omit or write "none" when empty.
- **Dropped**: for each adversary, the count of dropped findings and why (including unrunnable claims that failed the P0 admission bar or could have been proved offline).
