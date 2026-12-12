---
name: sitrep
description: "Summarize changes since the user's last message with every waiting decision actionable inline. Use for /sitrep."
disable-model-invocation: true
---

# Sitrep

Catch the user up on what changed since their last message (notifications and subagent outputs do not count), and make every decision waiting on them actionable from this reply alone.

Use [`/speak-human`](../speak-human/SKILL.md)'s voice: plain words, short sentences, no jargon. Describe user-facing outcomes ("the tests pass", not "CI is green"). Omit hashes, paths, commands, and counts unless needed to act. Name PRs, branches, and agents the way the user knows them.

## Gather (read-only)

Do not edit code, start jobs, or post externally. Collect your work, subagent reports, and current PR/CI/agent states since the user's last message. Verify every number against its source and flag any correction.

An **action item** is a call only the user can make (product choice, approval, irreversible action, or missing access), including older unresolved items. Work you can do yourself is not an action item; never invent calls to fill space. For an unrequested irreversible step waiting on the user, give one line and no visual. For each item, gather its link (if available), user impact, evidence, risk, and your recommendation (`unknown` for missing required facts).

## Reply structure

Spend words on decisions, not history. Keep the summary brief (~100 words max, shorter when little happened) and give every waiting item its own concrete entry (never replace items with a count or bare link).

1. **Opener:** One short sentence naming what waits on the user (or that nothing does; if nothing happened and nothing waits, stop).
2. **What happened (visuals when a UI or diagram beats prose):** For visible UI changes or structural flows where a picture beats prose, embed inline screenshots/videos or a small diagram first; skip visuals for terminal CLI and headless AWS/SAP infra runs. Then list one plain bullet per requested task stating outcome and real state (done, running, failed, or unchecked; never mark something waiting on the user as done, and don't repeat action items). Follow with at most three short lines that change what the user must know or do, plus one line naming remaining work you can handle yourself.
3. **Action items:** State the exact call (merge, approve, pick) and your recommendation (putting prerequisite or irreversible steps first), with PR/issue/agent links:
   - *Single item:* one bullet covering call, recommendation, user impact, evidence, and risk (even when low). Mention waiting cost only when it exceeds delay (deadline, data loss).
   - *Shared call across items:* state the call and recommendation once, then list items riskiest first (flagging any item where your pick differs).
   - *Choice between options:* list every weighed option with its gain, cost (which serves as the risk), and current state (place gain/cost under each screenshot when shown above).

## Visuals

A visual is a screenshot, video, Mermaid diagram, or generated image (not a Markdown table). Draw a diagram only when a picture beats prose (system flow, PR dependency stack, before/after fix, side-by-side options); never draw status lists, action lists, or disconnected boxes, and never repeat facts across text and visuals. Keep diagrams scannable (≤6 boxes, ≤8 plain words per box). Embed screenshots/videos inline only for visible UI changes (or write `"No screenshot yet"` with what changed on screen); do not fabricate screenshots for headless CLI or infra work, and never invent numbers or fake uncaptured screens.
