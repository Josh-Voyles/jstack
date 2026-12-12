# Never Block on the Human

The human supervises asynchronously. Follow [Scope](../safety-gates.md#scope), then make reasonable decisions within it. Local, reversible work can proceed while the human is away.

- For work within scope and the applicable gate, proceed and show the result.
- Make the system self-healing. When you notice a problem, log it and fix it in the next round.
- Use the [local offline gate](../safety-gates.md#local-offline) for code edits, tests, linters, and saved-template diffs. Follow [Authorized live reads](../safety-gates.md#authorized-live-reads) before querying live evidence.
- Follow [Always pause](../safety-gates.md#always-pause) for live execution, external writes, and irreversible actions. Continue any independent work within scope while approval is pending.
- Product direction comes from the human. Execution should not block.
