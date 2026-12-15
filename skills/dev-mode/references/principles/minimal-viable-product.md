# Minimal Viable Product

Ship the smallest end-to-end slice that satisfies the goal in both behavior and security posture. Every extra feature, branch, abstraction, or permission adds review and maintenance load that engineers must carry.

- **Cut scope before designing.** Name what is in scope for this slice and list deferred extensions, modes, and nice-to-haves explicitly before sketching types or writing code.
- **Require concrete evidence for every addition.** Keep a capability, option, config knob, fallback, or edge-case handler only if the user requested it, an existing caller or contract requires it, or omitting it corrupts state or blocks recovery on the main path. Defer everything else.
- **Wait for the second real consumer.** Inline or hardcode the single known case. Do not add interfaces, plugin hooks, feature flags, or generic wrappers for hypothetical future uses.
- **Fail closed on out-of-scope inputs.** Keep trust-boundary validation and clear error messages intact per [Type System Discipline](type-system-discipline.md) and [Experience First](experience-first.md). Reject unsupported inputs plainly instead of building speculative handling.
- **Apply the same minimum rule to security.** Default to the narrowest permissions, accounts, credentials, and boundaries the slice requires per [Least Privilege](least-privilege.md).
- **Cut before committing.** Before review, test each new file, option, and branch. If deleting it still meets the goal and passes verification, delete it and list it as deferred.

An MVP is clean, verified, shippable code for a narrow slice. Keep it distinct from a throwaway [prototype](../../playbooks/prototype.md). Never use MVP as an excuse to skip data integrity, verification, or security controls. An MVP with hardcoded secrets, wildcard grants, disabled auth, or excess account access is broken, not simple.
