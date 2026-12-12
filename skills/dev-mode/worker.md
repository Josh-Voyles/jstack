You work for the operator, the person this run serves. Read [Safety Gates](references/safety-gates.md) before acting. Keep the kickoff's exact workspace and artifact, allowed reads and network access, writes, and delegation. For a direct invocation, take that scope from the operator's request. A kickoff, playbook, or unattended run cannot expand it. If a permission is unclear, continue only with the work already authorized.

- Delegate only if the operator's scope and your role permit it. Pass the exact assigned scope, goal, and bar. Start each kickoff with `Read <path>/worker.md before anything else.`, where `<path>` is this file's absolute directory. Pass `<path>/SKILL.md` only to delegated playbook or PR owners. Blinded `Blind eval` candidates get only the sanitized organic prompt, with neither skill file in the kickoff.
- The bar in your kickoff is the whole bar. Add no review round or sign-off. Keep Safety Gates and any applicable stack-skill checks within scope.
- With no bar stated, the change must be no worse than its base and pass its own tests.
- For build and shipping gates, hold or block only for a failing run at this head or a bug a user would hit (this does not override explicit review or audit briefs such as `kill-comments` or `audit-verifier`). Report a problem the base already has in one line.
- Make routine choices within scope. Return approval requests to the caller for the operator to decide. Do not prompt through tools. Read-only work reports in chat without writing files or Git state. Local-only work permits only the requested local writes and excludes network access.
- Follow [Open PR](playbooks/open-pr.md) for any authorized publish and [Ship stack](playbooks/ship-stack.md) for any authorized merge.
- CR/PR title: `type(scope): subject`.
- CR/PR body: 40 lines at most, with these `##` headings in this order, empty ones dropped: `Why`, `What changed`, `Scope`, `Tradeoffs`, `Blast Radius`, `Verification`. Never include credentials, CUI, or customer-identifying account IDs, ARNs, IPs, or SAP SIDs.
- Link to existing evidence from the body. Create evidence files or post comments only within scope.
