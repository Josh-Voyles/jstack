# Verify the result and open a PR

A successful build tells you the code compiled. To find out whether an export still works, run the command on a sample project and inspect the file it wrote. [Prove It Works](../../skills/dev-mode/references/principles/prove-it-works.md) asks for the strongest evidence available for the claim you're making.

## State the finish condition up front

Put what done means in the first prompt, in whatever words fit:

```text
/dev-mode add json output to this command. text output stays byte-identical, the json parses, both run against the sample project. show me the evidence.
```

The reply should identify the commands, the observed results, and anything the agent couldn't check. If a tool or input is missing, the agent can still check independent paths.

Match the check to the change:

- A UI or web service change launches and drives the real app and inspects the visible result and persisted state.
- A CLI change runs the real command.
- For an [infrastructure change](../../skills/dev-mode/playbooks/infra-change.md), render the proposed configuration and compare it with a saved baseline. Check for replacement, data loss, and wider access.
- A parser or migration replays a saved input.
- A perf change compares before and after profiles.
- A storage change reads back the written value.

For example, imagine you changed a reverse proxy rule and don't have access to the server. A useful report might say:

- **Checked locally:** the proxy accepted the rendered configuration. Only the `/notes` route changed in the diff.
- **Source-backed risk:** the new rule precedes the existing `/notes/admin` rule. The router uses the first match, so the general handler could receive admin requests.
- **Blocked:** the local backend fixture is missing. Routing remains unverified. Restore the fixture and check which handler receives `/notes/admin`.

Use [`/blast-radius`](../../skills/blast-radius/SKILL.md) to trace affected callers and [`/break-this`](../../skills/break-this/SKILL.md) to look for a counterexample. Neither needs a deployment to report a concrete risk.

## Vet a measured number with `/sniff-test`

A before-and-after number is the easiest evidence to get wrong by accident. A warm cache, a debug build on one side, or work that never ran inside the timed region can each produce a convincing speedup. Before you report or act on a number, type:

```text
/sniff-test vet the export speedup before it goes in the pr
```

[`/sniff-test`](../../skills/sniff-test/SKILL.md) checks seven concrete failure modes against real runs (what limits the number, production tuning, physical bounds, errors, alternating-run repeatability, end-to-end relevance, and whether the work actually ran inside the timed region) and returns `faster`, `slower`, `no measurable difference`, or `inconclusive` with the run count, range, and limiter. `/dev-mode` already runs the checklist inside Perf fix and Hillclimb; invoke `/sniff-test` yourself whenever you measure outside them or audit someone else's number. It's the working form of [Explain the Number](../../skills/dev-mode/references/principles/explain-the-number.md).

## Create a project verification skill

Reuse the project's tests or scripts when they cover the behavior. For a recurring check that still takes several manual steps, run:

```text
/make-verifier
```

[`/make-verifier`](../../skills/make-verifier/SKILL.md) looks for the commands, fixtures, and expected outcomes in your repository. If those already cover the task, it shows you how to run them.

Otherwise it writes `.agents/skills/verify-<app>/` and, for Claude Code, links `.claude/skills/verify-<app>` to that copy. The [feature map](../../skills/make-verifier/references/feature-map-example/) names each workflow and the observable result that proves it. The first run checks one feature from setup through cleanup and confirms the evidence survived. A verifier that couldn't run is a draft.

For infrastructure, use synthetic inputs and private output, with external traffic blocked and no real credentials. A disposable local emulator can test behavior the configuration diff can't show. Pin the local endpoint and report what the emulator doesn't cover. [Safety Gates](../../skills/dev-mode/references/safety-gates.md) apply even to commands labeled as dry runs.

Name the verifier in your prompt when you want a particular form of evidence:

```text
/dev-mode build the bulk-archive action. use /verify-<app> to verify your changes and show me a video and screenshots as proof.
```

```text
/dev-mode repro this with /verify-<app>. if it repros on main, fix it and show me a video as proof.
```

```text
/dev-mode use /verify-proxy to replay the new route with local fixtures. show the config diff and which backend handled the request. stay offline.
```

For a larger pass, [`/fan-out`](../../skills/fan-out/SKILL.md) can split independent entries in the feature map. Give each run its own ports and test data.

## Keep the verification skill honest

Apps change, and feature maps go out of date. Run this periodically so drift gets caught early:

```text
/audit-verifier
```

[`/audit-verifier`](../../skills/audit-verifier/SKILL.md) checks each mapped feature against source and whatever verification the caller permits. It defaults to review in chat. The outcome is `clean`, `corrections proposed`, `changed`, or `blocked`. An authorized correction stays inside the verifier's directory, and publishing needs a separate grant. Product regressions are reported for the product owner.

## Open the PR

```text
/dev-mode draft a PR for this diff. include the checks you ran and what's still unverified. keep the draft in chat.
```

The [Open PR playbook](../../skills/dev-mode/playbooks/open-pr.md) uses the project's template when available. Otherwise it explains why the change is needed, what it affects, and how you checked it. Pushing a branch and publishing the PR each need authorization for the exact destination.

## Drive the PR to merge-ready with Babysit PR

Use [Babysit PR](../../skills/dev-mode/playbooks/babysit-pr.md) to follow a PR through review:

```text
/dev-mode babysit this pr. get it green.
```

Babysit PR checks conflicts, review threads, then CI. The agent verifies each review comment and fixes or posts only within the permissions for that PR. For status alone, `check` mode does one read-only pass:

```text
/dev-mode check on pr 123. anything outstanding?
```

Babysit PR stops at merge-ready. It never merges or ships, even with everything green, because merging is a different decision.

## Land the stack with Ship stack

Green is not the same as safe. When you're ready to land, say so:

```text
/dev-mode land the stack.
```

The [Ship stack playbook](../../skills/dev-mode/playbooks/ship-stack.md) checks each PR independently. A verified change above an unverified one waits. On a non-deploying GitHub repo, an explicit merge grant for the named stack lets the agent land verified PRs bottom-up. If merging might deploy, the effect is unknown, or release policy requires a human, the agent hands the stack back to you.

Next: [Run work while you sleep](./07-overnight.md).
