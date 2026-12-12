### Prototype

**You own the design decision, not the code. The prototype is a throwaway instrument. The real build follows Feature.**

Build the cheapest experiment that can settle the decision within [Safety Gates](../references/safety-gates.md). Use local assets and fixtures by default. Don't add a production dependency for a prototype.

1. Scope the decision the prototype exists to make: which layout, which interaction, which density, or for an empirical fork which behavior, timing, or approach. No decision means no prototype. Route to Feature.
2. When the design space is open, look at existing examples and compare plausible alternatives. Use external references only within scope. Skip when the direction is set.
3. Build in an authorized scratch directory, separate from production source. For a visual decision, use HTML, CSS, and JavaScript or the lightest available stack that renders the idea. For a behavioral or timing decision, use the smallest script that exercises the question.
4. When comparing alternatives, build 2-3 variants behind one switcher (buttons or a keypress), each labeled, so you explore the design space cheaply before committing (use [`war-game`](../../war-game/SKILL.md) when you want parallel independent attempts).
5. Verify on the matching surface. For a visual decision, screenshot each variant via the project's verification skill (`verify-*`) or screenshot harness and drive the interaction. For a behavioral or timing decision, observe the thing you are deciding by logging the timing, printing the output, or watching the render. The observation is the test here, not an assertion.
6. Present alternatives, tradeoffs, and a recommendation. The output is the decision plus the throwaway artifact, not shippable code. Hand the chosen direction to **Feature** (or `architect` for the shape) for the real build.

**Reply:** the variants explored, the evidence (screenshots for a visual decision, the observed output or timing for a behavioral one), tradeoffs, your recommendation, and the scratch path. Say plainly that the prototype is throwaway.
