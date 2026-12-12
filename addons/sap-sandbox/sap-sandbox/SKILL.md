---
name: sap-sandbox
description: Use only on explicit /sap-sandbox requests for isolated SAP test fixtures or verified sandbox targets.
disable-model-invocation: true
---

# SAP sandbox tests only

Use this skill only when the user explicitly requests it for an isolated test or sandbox. Limit work to the named test case. Prefer synthetic fixtures, local validation, and disposable emulators.

**Never access production, staging, shared systems, or any other environment.** This includes reads, diagnostics, indirect access through automation, and changes. Unknown, ambiguous, or mixed targets are out of scope. No approval, other skill, delegation, or unattended run can override this restriction.

Before accessing any SAP target, including a local instance, require its exact identity and independent local evidence that it is a dedicated test or sandbox environment. Check the target against a trusted test inventory and confirm credentials and connectivity are restricted to it. A label or verbal assurance alone is insufficient. If isolation cannot be established, stop at synthetic fixtures. Do not probe a system to find out what it is.

Only run an explicitly authorized test against the verified target. Stop on drift, unexpected data, or a broader target set. Report the test result, remaining gaps, and cleanup of disposable fixtures without exposing identifiers or secrets. Do not provide operational runbooks or instructions for administering live systems.
