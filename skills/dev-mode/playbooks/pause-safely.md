### Pause safely

**You own a clean stop. Leave a checkpoint a cold-start agent can resume from.** This is explicit only. On "keep going", "going to bed, keep going", or "don't stop", do not pause.

1. Follow the caller's scope and [Safety Gates](../references/safety-gates.md). Stop at the next safe boundary, start no new work, and stand down any subagents you started. Let an in-flight atomic step finish only if interrupting it would leave an inconsistent state. Report any resulting changes.
2. For report-only or read-only pauses, leave the worktree as it stands. Put the resume capsule in chat. Do not create a note, stash, commit, push, or edit. A prior publish does not authorize another write.
3. When the caller allows a local checkpoint, capture only the assigned work. A `wip:` commit and a private or ignored resume note such as `.scratch/<slug>-resume.md` are options only if the relevant writes are authorized. Leave unrelated changes untouched. If a **paper-trail** trail exists, link to it instead of duplicating it. Apply Safety Gates data hygiene to the note and reply.

**Resume capsule.** Record the goal, exact workspace and artifact, branch and head, unfinished changes, verified evidence, open gates, and first next action. Give any checkpoint and evidence paths. Distinguish what is on disk from what only appears in chat.
