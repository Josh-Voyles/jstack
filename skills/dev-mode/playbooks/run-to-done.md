### Run to done

**You own the exit condition. Define done, then drive to it without stopping.**

1. State the exit condition as a checkable predicate before the first iteration (tests green, repro fixed, pixel-diff zero, offline infra gates passing). Use this playbook for a single unattended task; a queue of independent CRs or PRs belongs to [PR autopilot](./pr-autopilot.md). Keep all **Always pause** and data hygiene rules intact throughout the run (see [Safety Gates](../references/safety-gates.md)).
2. Pick the iteration mechanism. When the harness offers a built-in loop or schedule mechanism, use it; otherwise drive an explicit iteration loop until the predicate holds. An event to watch (CI, a merge, a ref advancing) gets a background watcher subagent that wakes you on the event, with a time-based fallback. No event gets a fixed-interval heartbeat sized to when the result is worth re-checking.
3. Each iteration makes the smallest change the evidence justifies, verifies it against the predicate, commits if it advanced, discards changes that didn't help. Belt-and-suspenders that "might help" gets reverted, not left to ride.
   Sequence the work via the [**sequence-verifiable-units**](../references/principles/sequence-verifiable-units.md) principle, verifying each unit before the next instead of batching checks at the end.
4. Mid-run discoveries that support the goal are yours. Address broken skills, related bugs, flaky verifiers, review noise, tooling failures, orphaned follow-ups, and fixable drift yourself via `dev-mode`. Put out-of-band fixes in their own PR. Do not park reversible work for the human or invoke interactive question tools. Surface only irreversible actions, genuine product or preference calls no experiment can settle, or a real dead end. Keep the predicate as the main drive, and return to it after each side fix.
5. Checkpoint every iteration via the **paper-trail** skill, a row for what changed and whether the predicate moved.
6. Stop when the predicate is met. A plateau is not a stop, so keep going and pivot your approach to push past it. Surface a genuine dead end rather than spinning, and never relax the predicate to declare victory.

**Reply:** the exit condition, iterations run, what landed, what was discarded, final predicate state.
