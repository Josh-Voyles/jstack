### Write skill

**You own the skill's voice.**

1. Author the skill in Agent Skills format: a directory `<skill-name>/SKILL.md` with YAML frontmatter (`name`, a short 15-to-20-word single-scalar `description` stating what it does and when to trigger), concise operational steps, and bulky docs or executable helpers split into `references/` and `scripts/` with relative links. Follow the repo's frontmatter convention: set `disable-model-invocation: true` (and `"Use for /<name>"` in `description`) on workflow/slash skills; omit `disable-model-invocation` on domain guardrail skills and pair file-scoped ones with `paths:`. Run **unslop** over the prose.
2. Use the project's validator. In jstack, run `./scripts/validate-repo.sh` and update the relevant index, routing, and examples. Keep project-specific skills under `addons/<profile>/<skill>/`, with all required resources in that profile. Keep core workflows usable on their own.
3. Test cases if structural. Skip if subjective.
4. Run [**Open PR**](./open-pr.md).

When in doubt, delete. Keep only prose that changes a decision. Tell it to do the thing and skip the reason. Explain only when the rule is confusing without one. Match tone to scope. Point at structural sources (types, READMEs, config) per the [**encode-lessons-in-structure**](../references/principles/encode-lessons-in-structure.md) principle. Delegate to other skills by path. Don't restate. When you keep hitting a workflow that is not captured yet, propose a new skill.

**Reply:** summary of the skill, key design decisions, validation notes.
