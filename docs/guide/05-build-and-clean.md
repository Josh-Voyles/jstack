# Build the change and clean the diff

The build playbooks share one discipline. Say what you observed, and let the playbook demand the evidence. This page shows what to put in the prompt for each common build task, then the cleanup habit that keeps diffs reviewable.

## Prompt each build playbook with what you know

A bug prompt states the symptom and asks for a reproduction first:

```text
/dev-mode this command emits two records after a retry. repro first, then fix and verify.
```

A feature prompt states the behavior and what must not change:

```text
/dev-mode add a --json flag. text output stays byte-identical. verify both forms.
```

A refactoring prompt pins behavior before structure moves:

```text
/dev-mode move parsing into one module, zero behavior change. record the current output first and prove it's unchanged after.
```

A perf prompt states the measurement, not an impression:

```text
/dev-mode startup takes 1.8s on this fixture. trace it, fix the measured cause, show me before and after.
```

An infra prompt names the target partition, required offline checks, and the live-execution pause:

```text
/dev-mode update the GovCloud HANA backup CDK stack and Ansible role to use the new KMS key alias. run offline cdk synth --strict --no-lookups, compare the local assembly to the saved stack template, and run ansible-lint. report blast radius and rollback plan. pause before any live AWS, SSM, Ansible, or SAP command.
```

Each of these routes to its playbook ([Bug fix](../../skills/dev-mode/playbooks/bug-fix.md), [Feature](../../skills/dev-mode/playbooks/feature.md), [Refactoring](../../skills/dev-mode/playbooks/refactoring.md), [Perf fix](../../skills/dev-mode/playbooks/perf-fix.md), [Infra change](../../skills/dev-mode/playbooks/infra-change.md)), and the playbook supplies the steps you didn't type: reproduce before fixing, name the data shape before implementing, pin behavior before restructuring, profile before optimizing, or verify offline with blast-radius and rollback analysis before pausing for live approval.

For sustained improvement of one number, there's the [Hillclimb playbook](../../skills/dev-mode/playbooks/hillclimb.md). Give it the metric, a target, and a floor on attempts, and it loops one hypothesis at a time with a frozen measurement harness. It keeps wins and reverts everything else.

Both perf playbooks run [`/sniff-test`](../../skills/sniff-test/SKILL.md) on their numbers. Perf fix vets its baseline and every number after it, and Hillclimb vets its harness before freezing it. [Verify and ship](./06-verify-and-ship.md#vet-a-measured-number-with-sniff-test) shows when to type it yourself.

Sometimes you want the cause before any fix. For a live symptom (leak, idle CPU spin, glitch) or a captured profiling artifact (cpuprofile, trace, spindump, heap snapshot), the [Forensics playbook](../../skills/dev-mode/playbooks/forensics.md) reads the artifact or captures read-only signals and maps the hot path to source without modifying code:

```text
/dev-mode here's a cpuprofile from the slow startup. tell me where the time goes and which source lines own it. no fix yet.
```

## Write the failing test first with `/tdd`

When a bug has a cheap local test path, the whole prompt can be two words:

```text
/tdd implement
```

In context, that's enough. [`/tdd`](../../skills/tdd/SKILL.md) writes the smallest test that fails for the intended reason, then the fix, then reruns the test. If a test would need broad harness setup or brittle mocks, the skill says so and uses the closest executable check instead. Don't force a test where a real command is stronger evidence.

## Stack and language rules

Six `paths:`-scoped skills auto-activate in Claude Code when you touch matching files (and `/dev-mode` explicitly routes to them on Antigravity, OpenCode, and Codex), while `/sap-govcloud` activates specifically for SAP workloads:

- [`strict-ts`](../../skills/strict-ts/SKILL.md) (`**/*.ts`, `**/*.tsx`): discriminated unions, `unknown` at boundaries, exhaustive variants, schema-derived types.
- [`cdk-govcloud`](../../skills/cdk-govcloud/SKILL.md) (`cdk.json`, `cdk/**`, `stacks/**`, `constructs/**`, `aspects/**`, `*-stack.ts`, `*-construct.ts`, `*-stage.ts`): partition-safe `Aws.PARTITION` ARNs, stateful logical ID stability, KMS/IMDSv2/FedRAMP defaults, no-lookup synth and offline saved-template diffs, and approval before `cdk deploy`.
- [`ansible-ops`](../../skills/ansible-ops/SKILL.md) (`ansible.cfg`, `.ansible-lint`, `site.y*ml`, `playbooks/**`, `roles/**`, `molecule/**`, vars/inventories): FQCNs, `changed_when`/`failed_when`, `no_log`, check-mode safety, and rolling HA controls (`serial: 1`).
- [`aws-ssm`](../../skills/aws-ssm/SKILL.md) (`ssm/**`, `*ssm*.y*ml|json`): schema validation, partition-safe `assumeRole`, `MaxConcurrency`/`MaxErrors` caps, and live execution pause.
- [`strict-python`](../../skills/strict-python/SKILL.md) (`**/*.py`): typing, safe `subprocess`, `boto3` `ClientError`, paginators, waiters, FIPS/partition handling, and `pytest`/`moto`.
- [`strict-bash`](../../skills/strict-bash/SKILL.md) (`**/*.sh`, `**/*.bash`): `set -euo pipefail`, quoting, traps, idempotency, GNU/BSD portability, and `shellcheck`.
- [`sap-govcloud`](../../skills/sap-govcloud/SKILL.md): SAP HANA/NetWeaver/Pacemaker/STONITH/Backint/STIG guardrails for SAP workloads on AWS GovCloud (`aws-us-gov`).

## Clean before you commit

The [Open PR playbook](../../skills/dev-mode/playbooks/open-pr.md) strips AI slop from the diff before each commit (narrating comments, unsupported guards, dead compatibility paths, and unrelated edits), and `dev-mode` applies [`/unslop`](../../skills/unslop/SKILL.md) to the PR description and commit bodies.

For prose, `/unslop` takes a target and any extra rules you have:

```text
/unslop the readme changes, no emdashes
```

Use `/unslop` on harnesses with skill commands. In interactive OpenCode V2, select `@unslop` from the picker. See [setup](./01-setup.md#run-your-first-task) for headless runs.

## Strip the comments with `/kill-comments`

Comments need their own pass, and not from the agent that wrote them. An author defends its comments the way you'd defend yours. So before review, hand them to fresh eyes:

```text
/kill-comments the diff
```

[`/kill-comments`](../../skills/kill-comments/SKILL.md) uses a fresh reviewer when delegation is in scope. The keep list includes license headers, public API contracts, and external constraints the code cannot express. A surprise in your own code comes back as a refactor flag. In review-only mode, the skill reports proposed deletions and fixes; it applies them only when edits are authorized. For a constraint like "do not remove", it can propose a type, test, or lint.

The division of labor is worth keeping straight: strip slop from the code before commit, `/unslop` cleans it out of prose, and `/kill-comments` hands the comments to a fresh reviewer who didn't write them.

**Pitfall:** cleanup is not optional polish. A diff with narrating comments and defensive dead weight reads as unfinished to reviewers, and the extra code is where the next bug hides. Clean the diff before you commit, not after review calls it out.

Next: [Verify and ship](./06-verify-and-ship.md).
