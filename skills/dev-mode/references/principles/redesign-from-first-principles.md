# Redesign From First Principles

When integrating a change, don't bolt it onto the existing design. Redesign as if the requirement had been a foundational assumption from the start.

- Read all affected files and understand the current design
- Ask: "if we were writing this from scratch with this new requirement, what would we build?"
- Propagate the change through every reference: types, docs, examples, rationale sections
- Think about the whole redesign, then deliver it incrementally

This is the method for preserving option value when integrating changes into an existing design.

**Stateful infrastructure exception:** For stateful cloud or SAP resources (CDK/CloudFormation logical IDs backing EBS/HANA volumes, KMS keys, S3 buckets, databases, VPC/TGW routing, active IAM roles, or Pacemaker clusters), deliver redesigns via expand-then-contract (preserve logical IDs, enforce `RemovalPolicy.RETAIN`, or run a phased blue/green cutover with a verified rollback path) instead of destructive replacement.
