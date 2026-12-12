---
name: aws-ssm
description: "Safe AWS SSM Automation and Run Command authoring, targeting, and blast-radius controls. Use for /aws-ssm or SSM docs."
paths: ["**/ssm/**/*.yml", "**/ssm/**/*.yaml", "**/ssm/**/*.json", "**/*ssm*/**/*.yml", "**/*ssm*/**/*.yaml", "**/*ssm*/**/*.json", "**/*ssm*.yml", "**/*ssm*.yaml", "**/*ssm*.json", "**/documents/**/*.yml", "**/documents/**/*.yaml", "**/documents/**/*.json", "**/runbooks/**/*.yml", "**/runbooks/**/*.yaml", "**/runbooks/**/*.json", "**/automation/**/*.yml", "**/automation/**/*.yaml", "**/automation/**/*.json"]
---

# AWS SSM

Apply [**make-operations-idempotent**](../dev-mode/references/principles/make-operations-idempotent.md) and follow [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md). When SAP workloads are in scope, read [`../sap-govcloud/SKILL.md`](../sap-govcloud/SKILL.md) if installed.

## Document authoring

- **Schema and strict inputs:** Declare `schemaVersion` (`'0.3'` for Automation, `'2.2'` for Command), type every parameter, and set `allowedPattern` / `allowedValues` to reject shell metacharacters or malformed IDs. SSM document parameters do not support `SecureString` references or `NoEcho`. Pass only a secret name or ARN and fetch the value at runtime with Secrets Manager `GetSecretValue` or Parameter Store `GetParameter(WithDecryption=True)` under the intended least-privilege execution role. Keep the value out of logs and outputs.
- **Command vs Automation actions:** Use plugin `aws:runShellScript` in Command (`'2.2'`) documents; in Automation (`'0.3'`) documents, use action `aws:runCommand` (invoking `AWS-RunShellScript`) or `aws:executeScript`. Pass inputs to `aws:executeScript` via `InputPayload` instead of interpolating `{{ Param }}` into shell or script strings, and use the current `python3.11` runtime in GovCloud.
- **Explicit role and partition safety:** Pass an explicit least-privilege `assumeRole` in Automation documents using `arn:{{ global:AWS_PARTITION }}:...` or parameterized ARNs. Never hardcode `arn:aws:` or rely on over-privileged instance profiles.
- **Idempotent steps with guards:** Check current state before mutating (`aws:assertAwsResourceProperty` or a read-only shell probe), set explicit `timeoutSeconds`, and define `onFailure` paths (abort or rollback) instead of silently continuing past partial failures.
- **Embedded scripts:** Any inline Bash or Python inside `aws:runShellScript`, `AWS-RunShellScript`, or `aws:executeScript` must follow [`../strict-bash/SKILL.md`](../strict-bash/SKILL.md) (if installed: `set -euo pipefail`, quoted variables) or [`../strict-python/SKILL.md`](../strict-python/SKILL.md) (if installed: `ClientError` handling, paginators, waiters).
- **Private artifact staging:** Never fetch packages, scripts, or binaries from the public internet inside SSM steps. Stage version-pinned, checksum-verified artifacts in a KMS-encrypted S3 bucket or private repo reachable via VPC endpoints (`ssm`, `ssmmessages`, `s3`, `kms`; `ec2messages` is legacy on current SSM Agent).
- **Logging without leaks:** Stream command output to KMS-encrypted S3 or CloudWatch Logs with retention configured. Run Command S3 output is written by the EC2 instance profile role (not `ssm.amazonaws.com`), so avoid `aws:SourceAccount` on that bucket policy (use `aws:PrincipalAccount` or `aws:PrincipalOrgID`). Never print secrets, credentials, or Parameter Store `SecureString` values to stdout/stderr.

## Targeting and blast-radius controls

- **Never target all instances blindly:** Require explicit tag filters, resource groups, or instance IDs verified against the target environment.
- **Rate-controlled Automation and concurrency caps:** Always set `MaxConcurrency` and `MaxErrors`. Serializing multi-step HA patching per node in Automation requires `TargetParameterName` + `Targets` (`MaxConcurrency: "1"`, `MaxErrors: "0"`); passing `InstanceIds: StringList` directly to `aws:runCommand` does not serialize multi-step Automation per node. For SAP, HANA, Pacemaker HA clusters, or production hosts, default to `MaxConcurrency: "1"` and `MaxErrors: "0"` unless the operator approves higher parallelism.
- **Pre-flight before mutation:** For SAP/HA nodes, assert cluster status, HSR replication state, and maintenance-mode prerequisites before running patching, kernel, or OS changes.

## Verification and pause gate

- Validate JSON/YAML syntax, schema structure, and embedded scripts (`shellcheck`, `ruff`, unit tests) locally first.
- Before authorized live reads such as `describe-document` or `list-command-invocations`, verify the exact profile, account, partition, and region per [Safety Gates](../dev-mode/references/safety-gates.md#authorized-live-reads).
- **Always pause for explicit operator approval** (per [`../dev-mode/references/safety-gates.md`](../dev-mode/references/safety-gates.md)) before running `aws ssm send-command`, `aws ssm start-automation-execution`, `aws ssm start-session`, `aws ssm create-document`, `aws ssm update-document`, `aws ssm delete-document`, `aws ssm put-parameter`, `aws ssm delete-parameter`, or State Manager / Patch Manager association mutations (even in dev or sandbox accounts, including read-only SSM Run Command on live AWS/SAP hosts). Show the exact document, targets, parameters, `MaxConcurrency`/`MaxErrors`, and rollback path.
