---
name: write-agent-file
description: "Author or update concise, source-verified AGENTS.md, CLAUDE.md, GEMINI.md, and scoped agent rule files. Use for /write-agent-file."
disable-model-invocation: true
---

# Write agent file

Write or update always-loaded agent instruction files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.claude/rules/`, and `.agents/rules/`) as concise, source-verified guardrails. In review mode, report findings and proposed edits in chat without modifying files.

## 0. Laziness gate

Skip creating a root agent file if code, types, linters, and scripts already enforce everything and no non-obvious commands or invariants exist. Explain what enforces the rules and stop.

## 1. Interview the repo

Inspect manifests, CI, linters, tests, and entry points directly. Record only non-obvious commands, boundaries, and unenforced traps. Never mirror file trees, CSS tokens, config tables, or tool defaults.

## 2. Canonical layout

Maintain one canonical root file at `AGENTS.md`. Use thin pointers or symlinks for `CLAUDE.md` or `GEMINI.md` only when needed. Never duplicate prose across sibling files.

## 3. Filter and draft

Read and apply [Step 2 of prune-rules](../prune-rules/SKILL.md#2-enforce-first-and-delete-dead-prose), [Encode Lessons in Structure](../dev-mode/references/principles/encode-lessons-in-structure.md), and [unslop](../unslop/SKILL.md). Keep these boundaries while drafting:

- Put task-scoped guidance in on-demand skills or path-scoped rules under `.claude/rules/` or `.agents/rules/`.
- Push back when a prompt asks to inline large design or code catalogs into a root file. Propose a pointer to the source of truth or an on-demand doc instead.
- Never write completeness checks that force copying source tokens or constants into prose.

## 4. Verify and hand off

Follow [Safety Gates](../dev-mode/references/safety-gates.md) and [Prove It Works](../dev-mode/references/principles/prove-it-works.md). Verify every command, path, and invariant against the implementing code. For a synthesized rules file, run an independent read-only verifier pass when scope permits delegation. Point to `/prune-rules` for ongoing pruning and ablation, and point to `/mistake-proof` for recurring failures.
