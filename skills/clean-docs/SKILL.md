---
name: clean-docs
description: "Layered technical writing standard (Diátaxis, RFCs, runbooks, Google style, STE). Use for /clean-docs or docs, RFCs, READMEs."
disable-model-invocation: true
---

# Clean docs

Write so a tired engineer understands on the first read. Read and apply [`../unslop/SKILL.md`](../unslop/SKILL.md) directly to every doc this skill touches (`unslop` owns the slop-pattern catalog: AI vocabulary, filler, hedging, active voice, em dashes, one name per concept). In engineering docs, `/clean-docs` overrides ambient prose or humanization skills and preserves exact technical terms and units (`throughput`, `IOPS`, `MiB/s`, `RTO/RPO`). When a rule makes a sentence worse, fix it another way or leave it alone.

In review, return observations and proposed wording in chat. Edit files only when the caller has granted edits.

- Write the real symbol, file, flag, or command name, not a synonym. Define a named pattern the first time it appears.
- Mix sentence lengths, keep one thought per sentence, and be concrete ("a column rename fails the build", not "schema changes can cause issues").
- Have a view in explanation. Keep reference dry.

## Pick the mode first (Diátaxis, RFC/ADR, or runbook)

One document, one mode. Don't mix modes. Split and link instead.

- **Tutorial (learning by doing):** State what the learner builds and what visible result each step produces. Explanation gets one clause and a link.
- **How-to (steps to a goal):** Solve a specific task, assume competence, action only, allow forks. Name the guide by the task.
- **Reference (lookup facts):** Describe only. Be dry, complete, and mirror the structure of the thing described.
- **Explanation (understanding and why):** One bounded topic with context, constraints, history, and alternatives. Opinion is allowed here and nowhere else.
- **RFC / ADR (design decision):** Organize into Context, Decision, Alternatives, and Blast Radius & Rollback. Name the constraints, rejected options, and concrete verification or rollback paths.
- **Operational Runbook / SOP (live procedure):** Organize into Preconditions, Read-Only Preflight, Stop Conditions, Execution, and Rollback. Put exact commands, expected outputs, and abort thresholds before any mutating step.

## Reader-directed & STE instruction rules

- Address the reader as "you" in present tense; write procedures as direct commands (never narration or passive).
- Put the warning, condition, or common case before the step it guards.
- Split instructions longer than ~20 words and other sentences longer than ~25 words.
- Never use "please", "simply", "easy", or "quickly" in a procedure; don't pre-announce or start consecutive sentences with the same phrase.
- Headings carry the point (one H1 per page, no skipped levels). Numbered lists for sequences, bullets for everything else; introduce lists with a complete sentence and keep items parallel.
- Link with words naming the destination. Code goes in code font, UI elements in bold; use serial commas and drop "etc.".

## Global English clarity

- Keep modifiers like "only" and "not" directly next to the word they modify, and break up long noun strings.
- Make every "it", "they", and "this" point at one obvious antecedent; never use "this" or "which" for a whole clause.
- Keep structural words like "that" and repeat articles in a series when needed to prevent misreading; show clearly what "and"/"or" joins.
- Avoid semicolons, ambiguous slashes, "(s)", idioms, and Latin abbreviations. Keep parenthetical text to concise technical qualifiers (such as `timeout (30 seconds)`) or complete clauses.

## Scope & repo specifics

- Product UI strings follow product copy guidelines, not this skill.
- Agent instruction files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.claude/rules/`, and `.agents/rules/`) follow [`../write-agent-file/SKILL.md`](../write-agent-file/SKILL.md) (read directly), not this skill.
- Match the repository's formatter and language indentation rules (never use tabs in YAML). Write real paths, make counts/tree claims accurate at the landing commit, and include the command that regenerates them.
