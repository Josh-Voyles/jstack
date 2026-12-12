---
name: architect
description: "Sketch types, signatures, and module boundaries before writing cross-boundary code. Use for /architect."
disable-model-invocation: true
---

# Architect

Before writing code, trace every system the change touches, then sketch two different shapes for it (types, signatures, module boundaries) and pick the one where each piece of state has one owner, each task has one way to do it, and callers need to know least. Redesign instead of patching if workarounds repeat. For deployed stateful cloud or SAP infrastructure, also map resource ownership, logical-ID stability, and a phased expand-then-contract migration so redesigns never cause single-wave destructive replacement.

For a large or contested design, read [`../war-game/SKILL.md`](../war-game/SKILL.md) directly (avoid calling the `Skill` tool in Claude Code where `disable-model-invocation` blocks it; in OpenCode, load it via direct file read or the harness skill path) and follow it instead of sketching alone.
