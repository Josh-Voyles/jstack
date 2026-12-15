---
name: aws-infra
description: Review AWS CDK, CloudFormation, and AWS automation changes with local assertions, template comparisons, and optional isolated emulation.
---

# AWS infrastructure

Use the project's own build system, test commands, and deployment process. Do not infer a deployment command from the presence of CDK. Work from scoped local inputs first.

## Verify the change

1. Check the repository's existing assertions, such as `Template.fromStack`, `cfn-lint`, `cfn-guard`, or `cdk-nag`. Scope any suppression to the resource and explain the constraint.
2. For a project using the standalone CDK CLI, run `cdk synth --strict --no-lookups` only in an isolated runner without external network or ambient credentials. Compare the resulting assembly against a saved baseline for the same stack with `cdk diff --app <local-assembly> --no-lookups --method=template --template <saved-template> <stack>`. Use the package's own targets when it wraps the CLI. Missing inputs block the affected check. Never fall back to live lookups or a default diff, which can create a change set.
3. Review additions, removals, and replacements together. Moving a construct can change a logical ID. Check `DeletionPolicy`, `UpdateReplacePolicy`, state retention, exports and consumers, and a reversible migration path. Inspect changes to IAM trust, permissions, public access, encryption, and network boundaries. Require least-privilege IAM actions and exact resource ARNs, flag unjustified wildcards, keep AWS accounts, roles, credentials, and resources to the minimum the task requires, and avoid speculative stacks or cross-account trusts.
4. If the project supports `aws_emulator` or `floci-cli`, exercise the relevant behavior with dummy credentials, a pinned local endpoint, and external egress blocked. Verify the service and feature are supported. Clean up only test-owned resources. Report what emulation cannot establish about a deployed environment.

## Automation and access

- Derive partitions and regions from configuration. For SDKs, use modeled errors or service error codes, bounded timeouts and retries, paginators, and waiters where supported. Test at the service boundary with existing fixtures or stubs. Keep dry runs free of live calls.
- A live query needs a specifically authorized target. Establish the expected profile, account, partition, and region before contact. Pin `--profile` and `--region` on `aws configure list` and `aws sts get-caller-identity`, check the effective settings and identity, and keep them pinned. Stop on ambiguity or mismatch.
- A read grant never permits execution on hosts, deployment, or writes. Require separate explicit permission for each effect and target. Do not expose credentials, customer identifiers, context files, private templates, or SDK wire logs.
