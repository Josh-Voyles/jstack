# Migrate Callers Then Delete Legacy APIs

When introducing a new internal API while old callers exist, migrate every caller and delete the legacy API in the same wave instead of preserving compatibility layers.

- Update tests to assert the new contract, and delete tests that only protect pre-refactor implementation details.

**When this applies:**
- No external users depend on backward compatibility
- The project can absorb coordinated breaking changes
- The new API is part of a simplification or refactor initiative

For persistent data or external consumers, [migrate in phases](../../playbooks/infra-change.md). Verify the new path and rollback before retiring the old one.
