---
name: blast-radius
description: "Trace what a change could break beyond the diff and check the assumptions behind it. Use for /blast-radius."
disable-model-invocation: true
---

# Blast radius

Find the breakage a list of callers won't show. Work within [Safety Gates](../dev-mode/references/safety-gates.md). Never deploy, run commands on live hosts, or write externally as part of this review.

1. Read the requested diff, local branch, or authorized PR. Identify the behavior that changed, including defaults, dependencies, and effects the diff doesn't spell out.
2. Name the one or two facts safety depends on. For example, “Every reader accepts both record formats before the first new writer starts.” Look for a counterexample, including consumers outside the repository.
3. Trace the real path through pinned library versions, configuration precedence, execution order, and persisted state. Check relevant contracts: wire formats, migrations, resource identity, permissions, wildcard grants, new accounts or credentials, trust boundaries, retries, handler ordering, and teardown. Apply [Least Privilege](../dev-mode/references/principles/least-privilege.md) and flag any permission or boundary broader than the change requires. Cite `file:line` or a specific artifact. Never invent a consumer.
4. [Check the deciding facts](../dev-mode/references/principles/prove-it-works.md). Reuse a local test, replay a fixture, compare generated plans, or exercise an isolated emulator where supported. Run code when it can answer the question safely. If access, secrets, tools, or inputs are missing, follow the failure path in source and state exactly where the evidence stops.
5. For a broad change, consider an independent review via [war-game](../war-game/SKILL.md) if delegation is authorized.

**Reply:** Explain the change, the safety assumption, and the evidence for or against it. Separate reproduced outcomes, source-backed risks, and unverified consumers. For each material risk, give the trigger, impact, likelihood, and cheapest check that could settle it. Say what you cleared and why. Never equate an unavailable test with proof of safety.
