# Migrate Callers Then Delete Legacy APIs

When introducing a new internal API while old callers exist, migrate every caller and delete the legacy API in the same wave instead of preserving compatibility layers.

- Update tests to assert the new contract, and delete tests that only protect pre-refactor implementation details.

**When this applies:**
- No external users depend on backward compatibility
- The project can absorb coordinated breaking changes
- The new API is part of a simplification or refactor initiative

**Stateful infrastructure exception:**
- Never apply single-wave delete-and-recreate to stateful cloud or SAP resources (CDK/CloudFormation logical IDs backing EBS/HANA volumes, KMS keys, S3 buckets, databases, VPC/TGW routing, active IAM roles, or Pacemaker clusters).
- Preserve logical IDs (`overrideLogicalId` / CloudFormation refactor/import), enforce `RemovalPolicy.RETAIN`, or execute a phased blue/green cutover with a verified rollback path.
