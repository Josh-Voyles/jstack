---
name: code-recon
description: "Explain how a subsystem works, its runtime flow, and package ownership. Use for /code-recon."
disable-model-invocation: true
---

# Code recon

Explore the codebase to answer "how does X work?" questions.

If the scope is ambiguous, state your interpretation and explore. The user can redirect.

## 1. Explain

For small single-module repos or harnesses without subagents, explore directly in the current session using the same read-only brief below. Otherwise, spawn one read-only subagent that explores and explains in one pass (if the harness does not enforce read-only mode, verify `git status` is clean afterward). Give it the user's question and this brief:

> You are writing an architectural explanation for a senior engineer. Explore the codebase and write an explanation that a senior engineer unfamiliar with this area could read and walk away with a solid mental model. They should understand the architecture well enough to start working in it confidently. Cite concrete `file:line` references for key entry points, runtime flows, and package ownership. Do not edit files or run live cloud/host commands.

## 2. Present

Present the output with light edits for clarity or context from the conversation. Avoid rewriting it wholesale for standalone `/code-recon` runs; when invoked as a sub-step of `school-me` or `investigation`, condense or reshape it to fit that workflow.
