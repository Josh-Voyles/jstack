# Guard the Context Window

Route bulk reading, log scanning, and fan-out exploration to subagents, and keep concise findings and pointers in the main thread.

**Why:** Context overflow degrades reasoning quality, creates compression artifacts, and halts progress.

**Pattern:**
- **Size phases and cap scope.** Limit files per phase, set turn budgets, account for mechanism costs.
