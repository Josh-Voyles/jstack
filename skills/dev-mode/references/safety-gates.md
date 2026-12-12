# Safety Gates

Canonical execution, cloud-mutation, data-hygiene, and skill-precedence gates for `/dev-mode` and its workers.

## Scope

Before any action, establish the exact workspace or artifact and target the user authorized. Reads, writes, and delegation inherit that scope. Give each delegate only the sources and targets it needs within that scope. Get authorization before expanding it. Unattended mode changes cadence only.

## Local offline

Proceed with scoped, reversible local work in a runner with network egress denied and no ambient credentials or access to credential stores. If isolation is unavailable, mark the offline check blocked.

For CDK, run `cdk synth --strict --no-lookups` with scoped local context and mark synth blocked if context is missing. Diff the synthesized local assembly against a saved template for the same stack using `cdk diff --app <local-assembly> --no-lookups --method=template --template <saved-template> <stack>`. Mark the diff blocked if the local baseline is missing. Never fall back to cloud lookups or a live diff. Protected `cdk.context.json` files and saved templates still follow [Data hygiene](#data-hygiene).

## Authorized live reads

Query only live sources and targets the user has authorized. For AWS, establish the intended profile, account ID, partition, and region from that scope before STS or any AWS request. Pin `--profile` and `--region` on `aws configure list` to verify the effective profile and region, then on `aws sts get-caller-identity` to verify the account ID and ARN partition. Stop before querying if any field is missing or mismatched. Keep the verified profile and region pinned for the query.

A CDK template diff without a saved template reads the live stack. Use `cdk diff --no-lookups --method=template` on a local assembly with the named stack and verified profile, account, and region for that authorized read. Default `cdk diff` can create and delete a CloudFormation change set and requires explicit approval.

## Always pause

Get explicit operator approval naming the command or effect and its exact target before any live execution, external write, or irreversible action, even in dev or sandbox accounts. For an AWS write, verify and pin the target as in [Authorized live reads](#authorized-live-reads) before executing the approved command.

- **Mutating AWS, CDK, CloudFormation, SSM, IAM, KMS, EC2, S3, and networking commands:** `cdk deploy`, `cdk destroy`, `cdk bootstrap`, `cdk refactor`, `cdk import`, default `cdk diff` (Change Set mode), `aws ssm send-command`, `aws ssm start-automation-execution`, `aws ssm start-session`, `aws ssm create-document`, `aws ssm update-document`, `aws ssm delete-document`, `aws ssm put-parameter`, `aws ssm delete-parameter`, State Manager and Patch Manager mutations, and any other CloudFormation, IAM, KMS, EC2, S3, or networking write.
- **Live host, OS, Ansible, and SAP/HA cluster commands:** any Ansible run against a real inventory, including `ansible-playbook --check` with or without `--diff` (`check_mode: false` tasks still run); ad-hoc Ansible on live hosts; read-only SSM Run Command on live AWS/SAP hosts; SSH/SSM shell commands; and `HDB`, `hdbnsutil`, `sapcontrol`, `pcs`, or `crm` on live hosts.
- **Irreversible or externally visible actions:** rewrites of published branches (including force-pushes to shared branches), forge comments and review publication, deploys, CR/PR merges, data deletion, team chat posts, ticket/SIM updates, and customer messages.
- **Sole merge exception:** An explicit operator merge grant naming a specific GitHub PR, stack, or queue (`Ship stack` / `PR autopilot` full mode). This exception never applies to `code.amazon.com` CRs, AWS/CDK/SSM/Ansible/SAP mutations, live-host commands, deploys, or GitHub-hosted AWS/GovCloud/SAP infra repos where merge triggers a deploy pipeline.

## Data hygiene

Applies across FedRAMP, DoD IL4-IL5, ITAR, and CUI environments:

- Never commit or paste credentials, CUI, or customer-identifying AWS account IDs, ARNs, private IPs, or SAP SIDs/hostnames into CR/PR descriptions, committed `decisions.tsv` logs, external web queries, or world-readable `/tmp` files.
- Never commit protected values in CDK context files or saved templates.
- Store sensitive temporary captures and working files only in private `chmod 700` scratch directories.

## Global skill precedence

- Official global `aws-*` skills supply AWS service mechanics, but `pstack_mod` GovCloud and SAP guardrails override partition (`aws-us-gov`), FIPS endpoints, `cdk.context.json` and CUI hygiene, CloudFormation telemetry markers (`AWSToolsMetrics`), `/tmp` logging, `aws sts get-caller-identity` + `aws configure list` prechecks, and Always-Pause gates.
- In engineering sessions, `dev-mode`, `unslop`, `clean-docs`, and `kill-comments` override ambient prose styles or competing review plugins.
