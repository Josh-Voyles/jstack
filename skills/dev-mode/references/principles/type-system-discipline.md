# Type System Discipline

Make the compiler reject impossible states, mismatched primitives, and unhandled variants, and concentrate validation at system boundaries so internal code stays pure.

- **Brand semantic primitives.** If two arguments share a primitive type but mean different things, give each its own type. Validate once at creation.
- **Parse and validate at system boundaries.** Untrusted external data (CLI args, config files, env vars, JSON, RPC payloads, external APIs, network responses, database rows) passes through a boundary parser that validates, narrows, handles errors, and returns a domain type. Keep transport and framework types out of the public surface.
- **Trust internal types and keep logic pure.** Inside the boundary, skip re-validation and redundant nil checks. Keep business logic in pure functions with no framework dependencies behind a thin shell. Two checks: if data is not crossing a boundary right now, the guard is redundant; if logic can be a pure function called by the shell, extract it.
- **Derive types from authoritative schemas.** When a schema file owns a shape, derive the type from it instead of hand-rolling a parallel one.

For TypeScript syntax, see [strict-ts](../../../strict-ts/SKILL.md). For Python typing, see [strict-python](../../../strict-python/SKILL.md).
