### Authoring or modifying a skill

**You own the skill's voice.**

1. Author the skill in Agent Skills format: a directory `<skill-name>/SKILL.md` with YAML frontmatter (`name` and a single-scalar `description` stating what it does and when to trigger), concise operational steps, and bulky docs or executable helpers split into `references/` and `scripts/` with relative links. Run **unslop** over the prose.
2. Validate the skill: frontmatter has valid `name` and `description`, referenced files exist, cross-skill links resolve, and any helper scripts are executable.
3. Test cases if structural. Skip if subjective.
4. Run **Opening a PR**.

When in doubt, delete. Keep only prose that changes a decision. Tell it to do the thing and skip the reason. Explain only when the rule is confusing without one. Match tone to scope. Point at structural sources (types, READMEs, config) per the [**encode-lessons-in-structure**](../references/principles/encode-lessons-in-structure.md) principle. Delegate to other skills by path. Don't restate. A workflow you keep hitting but isn't captured → propose a new skill.

**Reply:** summary of the skill, key design decisions, validation notes.
