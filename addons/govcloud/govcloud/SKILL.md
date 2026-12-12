---
name: govcloud
description: Review AWS GovCloud infrastructure and CDK artifacts for partition and regional constraints. Use only for explicit GovCloud targets.
---

# GovCloud review

Use the project's documented build system and saved artifacts. A CDK file, language, or host OS alone does not indicate a GovCloud target.

- Resolve the intended region (`us-gov-west-1` or `us-gov-east-1`) and `aws-us-gov` partition from scoped inputs. Check service, resource, property, and endpoint availability in the target region. Mark unconfirmed availability as pending.
- Derive partitions in CDK with `Stack.of(this).partition` or `Aws.PARTITION`. Inspect generated ARNs, service principals, trust policies, and endpoint names for commercial-only assumptions. Check FIPS requirements, private connectivity, key ownership, and encryption against the project's controls.
- For stateful resources compare logical IDs, replacement properties, retention policies, and cross-stack references with a saved baseline. Review unintended metadata such as `AWSToolsMetrics`. Keep protected context, templates, account IDs, network details, and controlled data out of logs, commits, reviews, and external queries.
- Prefer local synthesis with lookups disabled and no ambient credentials or external network. A missing tool, baseline, or context blocks that check only. Never fetch it implicitly.
- For a separately authorized read, pin the intended profile and region, verify the effective configuration and caller identity against the expected account and partition, and stop on any mismatch. Do not initiate deployments, host commands, or other changes as part of review.
