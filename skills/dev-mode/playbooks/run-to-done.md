### Run to done

Use for one unattended task. For a queue, use [PR autopilot](pr-autopilot.md). Follow [Unattended work](../references/safety-gates.md#unattended-work) throughout.

1. State the finish condition, allowed workspace and writes, and a time or attempt limit before starting. For example: “The parser accepts the new format and the old fixtures still pass. Local work only, at most five attempts.” Use the caller's limit when given.
2. Use an isolated workspace for writes. Check the starting state and choose the smallest local check that distinguishes success from failure. Keep the run local by default. A permitted disposable emulator counts as local only with external access blocked.
3. Make one scoped change and recheck. Keep progress, undo only your own unsuccessful edits, and commit only when authorized. Log the outcome via [paper-trail](../../paper-trail/SKILL.md) if file writes are allowed. Record unrelated issues for later instead of opening side projects.
4. Enforce the [stop conditions](../references/safety-gates.md#unattended-work) across all attempts. If a requirement is blocked, finish independent checks within budget and hand off. Never loop on missing permissions or inputs. Cancel any watchers you started.

**Reply:** result against the original finish condition, changes kept, checks run, remaining gaps, and why you stopped. Draft a PR if requested. Publishing, merging, and deployment each require separate permission.
