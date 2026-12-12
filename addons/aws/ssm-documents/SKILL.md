---
name: ssm-documents
description: Author and review AWS Systems Manager Automation and Run Command documents. Use only for SSM documents.
---

# Systems Manager documents

Review the document locally. Keep authoring separate from publication and execution.

- Validate the schema (`0.3` for Automation, `2.2` for Command), parameter types, and allowed values. Treat inputs as data. Pass structured inputs to scripts instead of interpolating values into shell code. Reference secrets by name and resolve them only inside the intended execution role. Keep values out of outputs and logs.
- Distinguish Command plugins such as `aws:runShellScript` from Automation actions such as `aws:runCommand` and `aws:executeScript`. Use a least-privilege role and partition-aware ARNs. Check script syntax, pinned artifacts, bounded timeouts, idempotent retries, and failure or rollback handling.
- Inspect the resolved target set. Require explicit filters or IDs and bounded `MaxConcurrency` and `MaxErrors`. To serialize a multi-step Automation per target, use `TargetParameterName` and `Targets`. An `InstanceIds` list passed to one command does not serialize the whole automation.
- Use synthetic parameters and local schema checks or unit tests. A review never starts sessions, publishes documents, or sends commands, including read-only host commands. Any separate remote task needs a verified profile, account, partition, region, and exact targets. Require explicit authorization for the specific action and honor stricter project or environment restrictions.
