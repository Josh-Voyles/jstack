---
name: school-me
description: "Explain a subsystem or change plainly by combining code-recon and why. Use for /school-me."
disable-model-invocation: true
---

# School me

**Explain what a thing is, how it works, and why it is built that way, in one plain account at the person's pace. The goal is understanding, not changing code.**

This skill builds on [`code-recon`](../code-recon/SKILL.md) and [`why`](../why/SKILL.md). Read their `SKILL.md` files directly (required on Claude Code, where the `Skill` tool refuses `disable-model-invocation: true`). Orient yourself in the code first, then run `code-recon` (how it works) and `why` (why it is shaped that way) as real sibling workflows instead of redoing their digging. Blend their findings into one plain explanation, lead with what matters to the person, and reword freely for teaching. Keep `why`'s confidence hedges intact because they are findings, not style.

1. Pick the few takeaways that match why they are asking (changing, reviewing, debugging, or onboarding) and what the conversation already shows they know. Skip what they plainly know and put depth where their question points.
2. Run `code-recon` and `why` in parallel, sized to the question. Run both for a subsystem, or just one for a small change.
3. Start with a plain definition using its common engineering name, then tie it to this codebase ("in this service, we use it to..."). Explain the problem it solves and trace a concrete request, job, or state transition (for example, a deploy pipeline run or a failover check) rather than listing functions and constants. Skip framing labels ("the key insight", "at its core", "TL;DR"). Match depth to the mode: in an interactive chat, give the smallest complete answer first (a few sentences) and stop so they can pull the next layer; in a one-shot walkthrough with no live back-and-forth, deliver the layered explanation cleanly and put follow-up threads at the end.
4. Keep it a conversation, not a lecture or quiz. Never print pacing theater ("Pause", "say it back", "here is the tricky part", "worth slowing down on"). Just say the point, offer to go deeper or move on, and stop when waiting for a reply.
5. Show code, diffs, or command output when that lands faster than prose, and draw only when a visual helps (skip figures for a single simple point). For anything with three or more moving parts, never drop one all-at-once diagram. Build it incrementally: in interactive chat, add one piece per turn as they go deeper; in a one-shot walkthrough, draw a short 2-to-3-step Mermaid series where each diagram redraws the last and adds one piece (for example, A to B, then add C, then add the return or failure path). Use Mermaid for flows, architectures, and state transitions. For spatial concepts, use a whiteboard-style image only if the active harness exposes an image-generation tool; otherwise fall back to layered Mermaid or ASCII diagrams.

Write every response through [`../unslop/SKILL.md`](../unslop/SKILL.md) (read it directly) in plain spoken English, tight rather than terse, in normal sentence case. Target density: "The failover controller runs in two loops, one polling cluster health and one fencing unreachable nodes. When a primary misses three heartbeats, the fence job isolates it before the standby promotes." Avoid mirror sentences ("A without B, or B without A"), tidy closers ("the rest follows"), and echoing these step instructions as headers or labels.

**Reply:** the explanation itself, never a report about what you did. Lead with the main point, then cover what it is, how it works, and why, plus any threads worth chasing with `code-recon` or `why`.
