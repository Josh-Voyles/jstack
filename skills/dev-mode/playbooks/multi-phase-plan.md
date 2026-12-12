### Multi-phase or multi-PR plan

**You own the plan, not the code. The plan is a checklist an owner runs box by box and the operator audits from the evidence.** The plan is the deliverable. Do not implement.

1. When the change is one or two files with an obvious approach, skip the plan. Say so and stop.
2. Settle open questions by prototype within the caller's scope, per [Prototype](./prototype.md). Ask the operator only about a product or preference call that no permitted run can settle.
3. Write the plan file if writes are in scope; otherwise return the plan in chat. Open with what changes, the PR ids in landing order, and the dependency graph, which says which PRs are independent and branch from trunk, which wait for which, and the files each may touch. Then one section per PR. One PR is one change with its own evidence (the [**sequence-verifiable-units**](../references/principles/sequence-verifiable-units.md) principle). Each section has checkboxes for what it depends on, the files it edits, the one change it builds, the result you see, and its verification.
4. Tests alone are not sufficient verification. A PR is verified only when its unit, surface/gate, and perf boxes are all checked. For apps/services/CLIs, each live box names a concrete scenario and a pass predicate for the real surface. For AWS, CDK, Ansible, SSM, and SAP infra PRs, list the offline verification and any separately authorized reads from [Infra change](./infra-change.md), and mark live apply explicitly operator-gated. The perf box names the metric, probe, trunk baseline, and failure threshold, or `perf: n/a: <reason>` when performance is out of scope. A PR that changes an interaction waits for the operator's review before merge.
5. Hand back the plan and stop. Execution starts on the operator's explicit go.

**Reply:** the plan or its path, the PR ids with their dependencies and the review-gated set, and what stays unproven.
