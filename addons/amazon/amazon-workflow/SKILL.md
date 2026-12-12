---
name: amazon-workflow
description: Use for Amazon Brazil packages and Amazon code reviews, or when explicitly asked for /amazon-workflow.
---

# Amazon builds and reviews

- **Build with Brazil.** Read the package's `Config`, build scripts, README, and pipeline definitions. Use its documented `brazil-build` targets for builds, tests, and synthesis, including CDK packages. Check each target's side effects first. Never substitute direct CDK deployment, bootstrap, or other live commands. If the workspace, tooling, or inputs are unavailable, report the missing prerequisite and inspect available source and artifacts.
- **Review the artifact.** Compare local outputs with the saved baseline when available. Record replacements, permission changes, rollback considerations, and what still needs pipeline verification. Leave deployments to the operator's pipeline.
- **Use the configured review tools.** For `code.amazon.com`, use the repository's CR workflow. Read the installed `cr-description` skill if available for the description; otherwise summarize why, scope, risks, and verification. Match the exact repository, revision, and destination before using `cr` or `cr -r <CR-ID>`. Check the package locally first. A status request is read-only.
- Keep internal identifiers, credentials, and customer data out of shared evidence. Stay local unless the caller authorizes specific reads. Each push, submission, revision, or reply needs explicit permission for that target. Hand off approvals, merges, and releases to the operator, including on unattended runs.
