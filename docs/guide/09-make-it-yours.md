# Make it yours

`dev-mode` is a starting point. Because `./install.sh` symlinks directly to `skills/`, any tweak you make here takes effect immediately across Claude Code, Antigravity, OpenCode, and Codex. This page covers capturing lessons from a session, fixing a repo so agents stop repeating mistakes, pruning agent-facing prose, authoring a focused skill, and testing a skill change before you trust it.

Start smaller than you think. Prompt plainly, watch where agents fail, and add a skill or a check when the same failure shows up twice.

## Capture a session's lessons with `/postmortem`

Right after a task that taught you something, run:

```text
/postmortem that took way too long. capture what we learned so the next run doesn't repeat it.
```

[`/postmortem`](../../skills/postmortem/SKILL.md) reads the transcript, keeps only lessons that would change a future agent's work, and sorts the proposals into `Accepted`, `Rejected`, and `Backlog`. It waits for your approval before any skill changes. Approve a proposal only if it would change a future decision. One weird session is an anecdote, not a rule.

## Fix the environment with `/fix-mistakes`

When you correct agents for the same mistake again and again, the fix belongs in the repo, not in your next prompt. Rank the options by how well they hold:

1. Make the mistake impossible with architecture or a better data structure.
2. Block it with types, or with a lint or CI check whose error names the fix.
3. Catch it with a test.
4. Write it down as a doc or agent rule. Nothing fails when an agent skips a rule, so this comes last.

Human review isn't on the list. A reviewer who must catch the same mistake on every PR is the problem this fixes. [`/fix-mistakes`](../../skills/fix-mistakes/SKILL.md) does the work:

```text
/fix-mistakes agents keep calling the database client directly instead of going through the repository layer
```

It reads recent commits, reverts, review comments, and comments that explain workarounds, then groups the mistakes into classes. A class counts once it has happened twice. It fixes the most frequent classes one commit each, at the highest level that works, and proves each new check fails on a real past mistake. It also keeps a table in the agent instruction file that pairs each rule with what enforces it, so a rule that nothing enforces shows up as a repeat. The reply lists each class with its evidence, the level chosen, and why a higher level didn't work.

Run it with no argument and it finds the classes from history on its own. `/postmortem` and `/fix-mistakes` split the work. `/postmortem` improves skills from one session. `/fix-mistakes` changes the repo so a mistake class can't come back. Pair it with `/architect` when the fix is a new boundary.

## Prune agent-facing prose with `/prune-docs`

```text
/prune-docs
```

[`/prune-docs`](../../skills/prune-docs/SKILL.md) audits unstructured agent-facing markdown in scope (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.agents/**`, `.claude/**`, `.opencode/**`, and architecture docs), encodes mechanically enforceable claims as code, types, lints, or tests, and deletes claims that code or existing checks already enforce. If prose survives, it runs a 3-arm blinded ablation following the [Eval playbook](../../skills/dev-mode/playbooks/eval.md) and deletes any text that misses the pre-registered prune bar.

`/fix-mistakes` and `/prune-docs` split the work. `/fix-mistakes` starts from recurring agent mistakes and encodes fixes. `/prune-docs` audits existing docs, rules, and skills top-down and deletes prose that fails blinded ablation.

## Author a focused skill

When you already know the workflow you want to capture:

```text
/dev-mode write a skill for verifying database migrations in this repo
```

Writing a skill matches the [Authoring or modifying a skill playbook](../../skills/dev-mode/playbooks/authoring-a-skill.md), which writes standard Agent Skills format, validates the frontmatter and links, runs `/unslop`, and ships the result through the Opening a PR playbook. Agent-facing prose has a higher bar than human prose, because an unhelpful sentence becomes an instruction some future agent follows. Let the playbook hold that bar rather than writing a `SKILL.md` freehand.

A skill that must drive your app and prove behavior is a verification skill, so use [`/make-verifier`](../../skills/make-verifier/SKILL.md) and [`/audit-verifier`](../../skills/audit-verifier/SKILL.md) instead. [Verify and ship](./06-verify-and-ship.md#create-a-project-verification-skill) covers it in depth.

## Write docs to a standard with `/write-clean`

Skills aren't the only prose you ship. For docs, RFCs, readmes, PR descriptions, and commit messages:

```text
/write-clean review the readme changes
```

[`/write-clean`](../../skills/write-clean/SKILL.md) applies a layered standard. Its goal is prose that a tired engineer understands on the first read. It picks the document's mode first (tutorial, how-to, reference, or explanation), then works sentence by sentence: who does what, one thought per sentence, nothing readable two ways. Use it to review what you or an agent just wrote, or name it up front when you ask for a doc.

## Test a skill change blind

A skill edit affects every future session, so test it like the experiment it is. The same goes for adopting someone else's skill. Check that it makes the agent better on your work before you keep it.

```text
/dev-mode run the eval playbook on this skill change. same task for both variants, candidates stay blind.
```

When a skill keeps missing and you know what it should do, change and test it in one task:

```text
/dev-mode update the review skill so it flags missing migrations, and eval the change.
```

Asking for the eval up front keeps the edit honest. A fix written from one bad session tends to overfit that session, and over many edits the skill drifts. The eval catches the drift before it ships.

The [Eval playbook](../../skills/dev-mode/playbooks/eval.md) is built around one failure mode, the observer effect. An agent that knows it's being evaluated behaves differently. So candidate agents get an organic-looking task in sanitized directories, never the words "eval" or "candidate", and never each other's existence. One judge scores all outputs under neutral labels, and chain-following gets graded from which files each candidate actually read, not from what it claims.

Read every output yourself before accepting the verdict. If you disagree with the judge, suspect the rubric before you suspect your judgment.

**Pitfall:** don't edit a skill mid-task because it's misbehaving. Fix it in its own PR and keep the task moving. A skill edit that ships tangled into feature work is invisible to review and impossible to evaluate.

Next: [Recipes and pitfalls](./10-recipes-and-pitfalls.md).
