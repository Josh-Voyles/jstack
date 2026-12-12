# Recipes and pitfalls

Adapt these prompts to your project. See [more recipes](../../skills/dev-help/references/recipes.md) or [setup](./01-setup.md#run-your-first-task) if your agent doesn't use slash commands.

## Prompts to try

- **Understand before changing:** `/code-recon <subsystem>` then `/why <symbol or change>` (or `/school-me <subsystem>` for both in one diagrammed pass).
- **Restate a noisy report:** `/dev-mode read this thread. restate the underlying issue in plain english. don't change any code yet.` (or, with no playbook, `restate my goal and underlying problem in plain English before changing code`).
- **Stress-test a rough idea:** `/interrogate i want to migrate our auth sessions from cookies to short-lived tokens.`
- **Get a second opinion on a design:** `/war-game give a second opinion on this thread and our approach.`
- **Turn a settled design into a plan:** `/dev-mode turn this design into a plan. small PRs, each with a check. stop at the plan.`
- **Review an infrastructure change:** `/dev-mode check this backup role with the fixture inventory. compare the rendered config and explain how to roll back. stay local.`
- **Review a branch skeptically:** `/break-this the whole branch, but skeptically. don't change anything yet. no nitpicks unless it's an actual bug or regression.`
- **[Unattended run](./07-overnight.md):** `/dev-mode I'm stepping away. <goal> in a fresh worktree off <base>. done means <checks>. keep a local decision log. stop after two hours or when blocked.`
- **Quick catch-up or voice switch:** `/sitrep` (status + waiting decisions), `/speak-human` (plain-English restate), `/terse-mode` (terse telegraphic replies; `normal mode` to exit), `/unslop that, tighten it`.
- **One-line steers mid-run:** `i said the goal is to repro. i did not ask for a fix yet.` or `apply prove it works. show me the real output, not the build log.`

## The pitfalls

- **Enumerating skills in the prompt.** `"use /architect then /war-game then /break-this"` reorders steps the playbook already sequences. State the goal and constraints; name a skill only to override a default.
- **A vague finish condition.** `"make it better"` or a duration gives an autonomous loop nothing to check. Give a pass/fail predicate.
- **Leading with your theory of the cause.** The agent searches wherever you pointed. Ask it to restate the problem first, then share your hunch.
- **Taking the first design or polishing an abstract plan.** Settle open questions with prototypes or `/architect` before writing a plan or spending `/break-this` adversaries.
- **Parallel agents in one worktree.** They overwrite each other. Give each worker its own git worktree.
- **Looping without a reliable check.** Try the existing tests or a fixture replay first. Use `/make-verifier` when a recurring check needs a script.
- **Trusting an unvetted number or a green build.** Run `/sniff-test` on speedups/regressions, and require real-artifact output rather than `"it compiles"`.
- **Replacing persistent state by accident.** Check the generated plan for deletions and replacements. Migrate readers before retiring old storage. Follow [Safety Gates](../../skills/dev-mode/references/safety-gates.md) before any real host command, including Ansible `--check` against real inventory.
- **Assuming every harness handles `disable-model-invocation: true` the same way.** Claude Code hides slash skills and blocks its `Skill` tool, so lead with `/skill` or route through `/dev-mode`. In OpenCode V2, [select the skill from the picker or verify an explicit headless load](./01-setup.md#run-your-first-task). Antigravity and Codex ignore the flag, so use `--profile core` or `--exclude` to keep always-on catalogs lean.
- **Correcting the same mistake by hand.** `/mistake-proof` encodes the rule into architecture, types, lints, or tests so no later run repeats it.
- **Using `/war-game` for slice coverage.** `/war-game` runs N attempts on one brief and grafts winners; `/fan-out` fans out independent slices or races into one report.
- **Accepting every review comment or writing `SKILL.md` freehand.** Judge review comments skeptically (`/break-this` / `Babysit PR`), and edit skills via the [Write skill playbook](../../skills/dev-mode/playbooks/write-skill.md).

That's the guide. If you skipped ahead, go back to [setup](./01-setup.md) and run one real task. The habits stick from use, not from reading.

Back to the [guide index](./README.md).
