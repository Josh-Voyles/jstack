# Least Privilege

Apply the MVP mindset to security posture. Grant every component, identity, and workflow only the minimum permissions, accounts, credentials, and network reachability needed for the stated goal.

- **Start from deny-all.** Add only the exact actions and verbs the required code path uses, scoped to exact target resources, paths, tables, repositories, or namespaces.
- **Reject speculative wildcards.** Do not grant wildcard actions, wildcard resources, or admin roles unless a platform constraint prevents narrowing. When a broad grant is unavoidable, document the constraint, apply the tightest available condition or boundary, and flag it in review.
- **Minimize accounts, identities, and trust boundaries.** Use the fewest accounts, projects, environments, and cross-boundary trusts the goal requires. Reuse an approved identity only when its effective access and trust boundary fit. Keep separate identities or accounts when isolation, attribution, or policy requires them, without adding speculative accounts or piggybacking on a broad shared or admin role.
- **Minimize credentials and lifetime.** Prefer short-lived, identity-bound tokens over static secrets. Scope each credential to one environment and one purpose, and pass it only to the component that calls the protected endpoint.
- **Keep network and execution closed by default.** Bind privately, allow only required ingress and egress, and run processes, CI jobs, and automation steps unprivileged. Scope privilege elevation to the exact step that needs it.
- **Justify every new grant.** In reviews and diffs, state which required behavior each added permission, role, credential, or network opening enables and what breaks if it is removed.

For the agent's own runtime access, credentials, and approval boundaries, follow [Safety Gates](../safety-gates.md).
