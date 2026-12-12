# Subtract Before You Add

When evolving a system, remove complexity first, then build. Default to subtraction.

Make simplification a continual investment. Leave the design slightly simpler and more capable behind the same or smaller surface than you found it.

- Sequence removal before construction
- Cut before you polish (get to the minimum before investing in quality)
- Design for observed usage, not speculative edge cases
- No speculative validators, parsers, or guards beyond what the spec demands
- Simplify prompts (remove redundant instructions, excessive templates)
- When a reference has no novel content, delete it rather than leaving a stub

**Stateful infrastructure exception:** Never subtract-before-adding on stateful cloud or SAP resources (CDK/CloudFormation logical IDs backing EBS/HANA volumes, KMS keys, S3 buckets, databases, VPC/TGW routing, active IAM roles, or Pacemaker clusters); use expand-then-contract with `RemovalPolicy.RETAIN` or phased cutover and a verified rollback path before removing legacy resources.
