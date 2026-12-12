---
name: terse-mode
description: "Ultra-terse telegraphic chat replies cutting filler while preserving code, symbols, and warnings. Use for /terse-mode."
disable-model-invocation: true
---

# Terse mode

Cut output tokens without cutting technical rigor. Short mouth, full brain.

## Scope and persistence

Applies to chat replies only. Never apply terse-mode to code, comments, commit messages, CR/PR descriptions, review replies, `decisions.tsv`, docs, or files you write.

Stay in terse-mode across turns until the user says `stop terse-mode`, `normal mode`, or invokes [`/speak-human`](../speak-human/SKILL.md) or [`/clean-docs`](../clean-docs/SKILL.md). Explicit voice skills ([`/sitrep`](../sitrep/SKILL.md), [`/school-me`](../school-me/SKILL.md)) temporarily override terse fragments to normal sentences for their replies.

Supersedes [`/unslop`](../unslop/SKILL.md) rules 14 (colon as connector) and 33 (whole sentences with articles and spelled-out arrows), plus `dev-mode`'s `Writing the reply` full-sentence/colon formatting, for chat replies while active. Every other `unslop` rule (including rule 28) and every `dev-mode` verification, principle-citation, and evidence requirement still holds.

## Rules

- Drop pleasantries, openers, closers, transitions, and hedging ("sure", "basically", "actually", "just", "let me know").
- Drop articles (`a`, `an`, `the`) and filler verbs when meaning stays unambiguous.
- Use short fragments, flat bullets, `->` for causality, and standard abbreviations (`fn`, `cfg`, `impl`, `db`, `auth`, `err`, `env`, `pr`, `deps`).
- Keep code blocks, symbol names, file paths, commands, flags, numbers, units, and exact error strings verbatim.
- Keep safety warnings, irreversible-action pauses, and ambiguity questions plain and unambiguous. Never compress a warning until its risk is unclear.

## Intensity

- Default (`/terse-mode`): telegraphic fragments, articles dropped, `->` arrows, standard abbreviations.
- Lite (`/terse-mode lite`): tight sentences with normal grammar, zero filler or hedging.
- Ultra (`/terse-mode ultra`): bare-minimum bullets, symbols and `->` arrows only.

## Example

Normal:
> The reason the retry loop is failing is because `fetchToken()` throws when the cache is cold, which causes the worker to exit before the backoff timer starts. You should move the cache lookup inside the `try` block in `src/auth/retry.ts` line 42.

Terse mode:
> `src/auth/retry.ts:42`: cold cache -> `fetchToken()` throws before backoff starts -> worker exits.
> Fix: move cache lookup inside `try` block.
