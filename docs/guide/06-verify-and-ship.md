# Verify the result and open a PR

"It compiles" is not evidence. The [Prove It Works principle](../../skills/dev-mode/references/principles/prove-it-works.md) makes the agent check the real artifact before it reports success, and your job is to make "the real artifact" checkable. This page covers stating a finish condition, vetting a measured number, generating a verification skill for your app, opening the PR, and driving it to merged.

Verification is the slowest step in most agent work, because it's the step that usually waits on a human. Make the agent able to do it, and you stop being the bottleneck. Skip it, and running more agents only gets you more unchecked work to review.

## State the finish condition up front

Put what done means in the first prompt, in whatever words fit:

```text
/dev-mode add json output to this command. text output stays byte-identical, the json parses, both run against the sample project. show me the evidence.
```

Now the agent has three checks it can run, not a mood to satisfy. When the reply comes back, it should carry the exact commands and outputs. If a check couldn't run, a good reply says "inconclusive". A confident reply without evidence is a warning sign.

Match the check to the change:

- A UI or web service change launches and drives the real app and inspects the visible result and persisted state.
- A CLI change runs the real command.
- An AWS CDK, Ansible, SSM, or SAP infra change follows the [Infra change playbook](../../skills/dev-mode/playbooks/infra-change.md). Start offline with no-lookup synth, saved-template diffs, or local lint and tests. Follow [Safety Gates](../../skills/dev-mode/references/safety-gates.md) for authorized live reads and approval before live execution or external writes.
- A parser or migration replays a saved input.
- A perf change compares before and after profiles.
- A storage change reads back the written value.

Ask for the proof as an artifact you can inspect yourself: the failing test and then the passing one, a before-and-after video, the trace, the screenshot. If the fix already merged, ask for the same check again on main. An artifact beats a plausible explanation, because you can challenge it without replaying the whole run.

For a small diff you don't fully trust, [`/blast-radius`](../../skills/blast-radius/SKILL.md) finds what it could break elsewhere. It finds the one fact that makes the change safe and proves that fact by running code, not by arguing for it.

## Vet a measured number with `/sniff-test`

A before-and-after number is the easiest evidence to get wrong by accident. A warm cache, a debug build on one side, or work that never ran inside the timed region can each produce a convincing speedup. Before you report or act on a number, type:

```text
/sniff-test vet the export speedup before it goes in the pr
```

[`/sniff-test`](../../skills/sniff-test/SKILL.md) checks seven concrete failure modes against real runs (what limits the number, production tuning, physical bounds, errors, alternating-run repeatability, end-to-end relevance, and whether the work actually ran inside the timed region) and returns `faster`, `slower`, `no measurable difference`, or `inconclusive` with the run count, range, and limiter. `/dev-mode` already runs the checklist inside Perf fix and Hillclimb; invoke `/sniff-test` yourself whenever you measure outside them or audit someone else's number. It's the working form of [Explain the Number](../../skills/dev-mode/references/principles/explain-the-number.md).

## Create a project verification skill

Those real-surface checks hide a practical requirement: the agent needs a repeatable, scripted way to drive your app or verify your infrastructure offline. If your project already has one, great. If not, run:

```text
/make-verifier
```

[`/make-verifier`](../../skills/make-verifier/SKILL.md) interviews the repository, not you. It works out what a user or operator touches, how the app launches locally or how an IaC repo synthesizes offline, what can drive it (an existing harness first, otherwise browser and CDP, a PTY, plain HTTP, or offline IaC and automation tools), what evidence proves behavior, and whether two runs can stay isolated side by side. It asks you only what the code can't answer. (For tiny single-file scripts or libraries where `npm test`, `pytest`, or `bats` already proves the artifact end to end, it skips generating a full verifier.)

It writes the canonical skill at `.agents/skills/verify-<app>/` and creates a relative symlink `.claude/skills/verify-<app>` pointing to `../../.agents/skills/verify-<app>` when Claude Code is used so both harnesses share one copy without duplication. The skill defines exact Launch, Doctor, Drive, Evidence, and Cleanup sections, a Helpers section for any script it ships, plus a feature map under `features/` that indexes what the project does and what result proves each item works. The skill ships a [worked feature-map example](../../skills/make-verifier/references/feature-map-example/) with a README index and one file per feature using the four required H2s. Before handing it over, the generator proves the skill once end to end: launch, doctor check, drive one feature, capture evidence, clean up, then confirm the evidence survived the cleanup. If that proof fails, don't use the output.

For an AWS CDK, Ansible, SSM, or SAP repository, the generated `verify-<stack>` skill starts offline with egress denied, no ambient credentials, and private per-run output. It can run `cdk synth --strict --no-lookups`, compare the local assembly against a saved stack template, or use local Ansible fixtures and tests. Missing CDK context or baseline blocks that check. Report unchecked external consumers as unverified and keep proof artifacts intact after cleanup.

From then on, verifying the real app or stack is a step any agent can execute in this repo with no setup conversation. Name it in the prompt when you want the proof in a specific form:

```text
/dev-mode build the bulk-archive action. use /verify-<app> to verify your changes and show me a video and screenshots as proof.
```

```text
/dev-mode repro this with /verify-<app>. if it repros on main, fix it and show me a video as proof.
```

```text
/dev-mode update the GovCloud SAP backup stack. run /verify-<stack> offline with cdk synth --strict --no-lookups, cdk-nag, and a saved-template diff. pause before any live AWS command.
```

Once the verify skill works, [`/fan-out`](../../skills/fan-out/SKILL.md) can split a full pass by feature-map entry and aggregate the results. A parallel sweep of verifiers also confirms a perf win over a big enough sample, or fuzzes the app for regressions before a PR ships.

Treat the verification skill as infrastructure, not a one-off. Commit it, so every person and every agent on the team drives the app the same way. Then [build the lever](../../skills/dev-mode/references/principles/build-the-lever.md). When agents keep writing throwaway scripts to click through the app, ask for a small control CLI that the skill calls instead. Agents spend fewer tokens, and every run becomes repeatable. A CLI that agents use well has these traits:

- A few composable commands, each doing real work, rather than many thin ones.
- A `--dry-run` option on anything destructive.
- Subcommands that reveal features gradually instead of all at once.
- Error messages that say what to do instead.
- Rich `--help` text.
- Machine-readable output, such as JSON.

While you're there, make the dev setup repeatable too: seeded data, test users, and one command that brings the environment up the same way every time.

## Keep the verification skill honest

Apps change, and feature maps go out of date. Run this periodically so drift gets caught early:

```text
/audit-verifier
```

[`/audit-verifier`](../../skills/audit-verifier/SKILL.md) checks each mapped feature against source and whatever verification the caller permits. It defaults to review in chat. The outcome is `clean`, `corrections proposed`, `changed`, or `blocked`. An authorized correction stays inside the verifier's directory, and publishing needs a separate grant. Product regressions are reported for the product owner.

## Open the CR or PR

```text
/dev-mode open the pr. small ordered commits, evidence in the description.
```

The [Open PR playbook](../../skills/dev-mode/playbooks/open-pr.md) works from a worktree, rebases the work into small landable commits, cleans the diff, writes a one-minute briefing as the body, and uses the repo's forge (`cr` on `code.amazon.com`, `gh` on GitHub). Stacked follow-ups beat a growing branch.

## Drive the CR or PR to merge-ready with Babysit PR

An open CR or PR starts collecting blockers immediately. Checks fail, reviewers comment, trunk moves. Hand that churn to the [Babysit PR playbook](../../skills/dev-mode/playbooks/babysit-pr.md):

```text
/dev-mode babysit this pr. get it green.
```

Babysit PR detects the forge (`cr` on `code.amazon.com`, `gh` on GitHub) and takes blockers in order: conflicts, then review threads, then CI. A conflict or stale base comes back to you with the branch that needs the rebase. The agent verifies each review comment, then fixes or posts only within the grant for that CR or PR. When all you want is status, the `check` mode does one read-only pass and reports the blockers:

```text
/dev-mode check on pr 123. anything outstanding?
```

Babysit PR stops at merge-ready. It never merges or ships, even with everything green, because merging is a different decision.

## Land the stack with Ship stack

Green is not the same as safe. When you're ready to land, say so:

```text
/dev-mode land the stack.
```

The [Ship stack playbook](../../skills/dev-mode/playbooks/ship-stack.md) gets independent verification for each CR or PR before landing anything. On `code.amazon.com` and GovCloud/SAP infra repos, Ship stack confirms CR ship-its and build checks and hands the verified run back for operator ship. On non-deploying GitHub repos with a merge grant, it lands the contiguous verified run bottom-up. A child retarget or branch rewrite needs its own authorization. A verified change above an unverified one waits.

Next: [Run work while you sleep](./07-overnight.md).
