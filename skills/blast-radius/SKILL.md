---
name: blast-radius
description: "Find what a change could break elsewhere and prove safety by running code. Use for /blast-radius."
disable-model-invocation: true
---

# Blast radius

Find what a change breaks somewhere else, before it ships. Use for "blast radius of X", "what could this break", or reviewing a small diff you don't trust yet.

Companion to `code-recon` and `why`. `code-recon` tells you what the code does. `why` tells you why it's shaped that way. Blast radius tells you what it breaks somewhere else.

Listing the callers is not the job. The agent can grep those in a second. The job is the breakage grep won't show you.

## Safety and data hygiene

Follow [Safety Gates](../dev-mode/references/safety-gates.md), starting with [Scope](../dev-mode/references/safety-gates.md#scope).

- **Proofs first offline.** Follow the [local offline gate](../dev-mode/references/safety-gates.md#local-offline), including the saved-template diff for CDK. Use [authorized live reads](../dev-mode/references/safety-gates.md#authorized-live-reads) only for evidence within scope. This skill does not execute live commands on hosts or make external writes.
- **Data hygiene.** Never include customer account IDs, ARNs, private IPs, SAP SIDs, credentials, or CUI in writeups or external outputs.

## Don't trust your own writeup

A blast-radius writeup that sounds right is worthless. It reads as convincing whether or not it's true. So don't hand back the writeup. Find the one or two facts the whole thing depends on and prove them by running code.

### How sure are you

For each fact the change's safety depends on, get it as far down this list as is cheap, and say where it stopped.

1. You said so. Worthless on its own.
2. You pointed at the line. A real `file:line`, or the library's own source.
3. You showed the bad case can't happen. You walked the failure step by step and it doesn't reach.
4. You ran it. An offline script, synth assertion, or test that calls the real code and fails loud if you're wrong.
5. You verified it against an authorized live read or a locally running app.

Step 4 is usually one small script that imports the same library the app ships and calls the exact function you're worried about, or synthesizes the CDK/CloudFormation template offline.

## Steps

1. Read the scoped change. The diff, the symbols it adds, changes, and deletes, and what it now does differently, including the part the diff doesn't spell out. Use local branch commits or the working-tree diff, or read the named CR/PR if live forge access is authorized.
2. Find the one fact it's safe because of. Most changes that look risky are safe because of a single fact, like "this call only drops already-dead cache entries and does nothing else". Find that fact. If it holds, most risky cases are cleared at once. Spend your time here, not on a long list of maybes.
3. Look where grep stops. Read the source of the library, construct, or role you call, and check its pinned version and any local patch. Trace execution order and implicit contracts:
   - **CloudFormation and CDK:** logical ID replacement and `DeletionPolicy`/`RemovalPolicy`, cross-stack `Fn::Export`/`Fn::ImportValue` deadly-embrace locks (`aws cloudformation list-imports` is a live read), CDK `overrideLogicalId` 8-char hash suffix drift, and immutable replacement properties (such as `AWS::EC2::Volume.KmsKeyId`).
   - **AWS networking, IAM, and config:** shared Security Group ENIs blocking deletion or breaking peer workloads, KMS/IAM trust-policy and SCP boundaries, and SSM Parameter Store consumers.
   - **SAP HA and storage:** EBS `gp3` 125 MiB/s throughput default vs SAP HANA storage KPIs, Pacemaker fencing/failover timers, Pacemaker primary-before-secondary rolling order, and the `hdbnsutil -sr_state` rc=0 trap.
   - **Ansible and application contracts:** Ansible variable precedence and handler notify ordering, teardown hooks, JSON/YAML wire formats, DB schemas, feature flags, and downstream stacks or consumers three hops away.
4. Be honest about each risk. Give it a real chance of happening and a real cost if it does. Keep the risks you confirmed. List what you checked and cleared separately, and label external consumers you could not check as unverified. Cite a real `file:line` and never make up a caller or an API.
5. Prove the one fact. Write an offline script, synth check, or unit test that runs the real code (never live mutations), run it, and paste what happened.
6. For a big or wide change, read [`../war-game/SKILL.md`](../war-game/SKILL.md) directly (required on Claude Code; avoids nested `Skill` tool calls) and run it as a `war-game`. Ask more than one model the same question and merge the answers. Different models catch different real bugs.

## What to hand back

- **What it does.** What changed, including the part that isn't obvious.
- **The one fact it's safe because of.** State it, say which step you got it to, and show the proof. If you couldn't prove it, write unproven.
- **Risks.** Each names how it breaks, the `file:line`, how likely and how bad, and how to check. Paste the proof for the ones that matter.
- **Cleared.** What you checked and why it's fine.
- **Before you merge.** The cheapest test or repro that catches the real bug, including the script you wrote.

Write it through [`../unslop/SKILL.md`](../unslop/SKILL.md) (read it directly), cite real code, and scrub customer account IDs, ARNs, private IPs, SAP SIDs, credentials, and CUI per [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md).

**Reply:** the writeup above, with the one safety fact either proven or marked unproven.
