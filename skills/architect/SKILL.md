---
name: architect
description: "Sketch types, signatures, and module boundaries before writing cross-boundary code. Use for /architect."
disable-model-invocation: true
---

# Architect

Before writing code, trace the systems the change touches. Apply [Minimal Viable Product](../dev-mode/references/principles/minimal-viable-product.md) and [Least Privilege](../dev-mode/references/principles/least-privilege.md). Keep only the capabilities and boundaries the current slice needs, wait for a second real consumer before adding extension points, and narrow trust boundaries, accounts, credentials, and permissions to the minimum required. When there is a real choice, compare two shapes (types, signatures, module boundaries) and pick the one where each piece of state has one owner, each task has one way to do it, and callers need to know least. Redesign instead of patching if workarounds repeat. For persistent state, map ownership, stable identifiers, and a phased migration that preserves data.

For a large or contested design, read [`../war-game/SKILL.md`](../war-game/SKILL.md) directly (avoid calling the `Skill` tool in Claude Code where `disable-model-invocation` blocks it; in OpenCode, load it via direct file read or the harness skill path) and follow it instead of sketching alone.
