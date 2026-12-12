### Blind eval

**You own the experiment design. Plan, blind, run, synthesize.** Scale the design to the change: skip full evals for mechanical fixes, and use only the controls that can change the merge decision.

**Non-negotiables for blinding:**

- Keep `eval`, `test`, `judge`, `experiment`, `rubric`, `score`, `compare`, `benchmark`, `candidate`, `arena`, `bakeoff`, and `war-game` out of experiment-added visible paths and prompts. Keep organic project paths and files identical across arms except for the intended variant.
- The candidate prompt looks like an organic user request. State the goal, not the meta.
- Never prepend `Read <path>/worker.md` or `<path>/SKILL.md` to blinded candidate kickoffs; that leaks the live host skill into control arms.
- No chain-eliciting cues. Don't ask the candidate to list which skills, principles, or files they applied. Ask for design notes generally and grade chain-following from code shape, not self-report.
- Sanitize directory and slug names. Use project-shaped names a user might pick.
- Don't tell the candidate other candidates exist.
- The judge can know it's judging but sees outputs by sanitized label only, never by model name.
- Comparing two variants: one judge scores both sets in a single pass on one scale, blind to which set each output came from. For pairwise judging, swap A/B order across two passes (count order flips as ties) to cancel position bias, and check whether winners are simply longer (verbosity bias).

**Steps:**

1. **Frame and preregister.** Freeze the variants, tasks, grading checks, exclusion rule, and promote threshold before running. Pair the variant against an unmodified control arm on identical `(task, model)` cells. Add a negative-control task when the edit could over-trigger or bloat unrelated work. For multi-part edits, run an ablation (minimal subset or leave-one-out) so dead clauses do not ride along. Define deterministic behavioral checks first; write a 3-6 criterion rubric only for subjective dimensions a judge must score, and hold both back from candidates.
2. **Set up sanitized environments.** Give each candidate a separate working directory with the variant in place and the context an organic task would have. Freeze the artifact revision or content hash, exact workspace path, expected skill sources, and allowed tools for each run. Apply identical permissions across paired arms and keep each candidate inside its own workspace.
3. **Author organic prompts.** Use what a user would type. No leakage of what's being measured. Pilot baseline once to rule out ceiling or floor effects before scaling up.
4. **Spawn N parallel candidates** in separate sanitized directories (across different models when the harness supports multi-model subagents). Send only the sanitized organic prompt per `(task, model)` cell, with no host `worker.md` or `SKILL.md` kickoff lines. Run `k >= 2` independent trials per cell when stochastic variance could flip the verdict (report spread or `pass^k`, and call gaps inside noise inconclusive). Use a lighter model tier when available for agents that only dispatch, poll, or pack results.
5. **Grade deterministically first, then spawn one blinded judge** (from another vendor when available, otherwise a fresh independent subagent; skip the judge when deterministic checks decide the outcome). Pass outputs by sanitized label and the subjective rubric only, never model names or treatment labels.
6. **Verify exposure and isolation from the exact session trace.** Record the session ID and match it to the workspace before using [`../references/transcripts.md`](../references/transcripts.md) or captured JSONL stdout. Confirm treatment loaded or read the frozen variant, control did not, and neither arm read other runs, undeclared host skills, or Git history that exposes alternate variants. Check the actual skill source and tool calls. If traces are missing or mismatched, mark exposure and isolation unverified and grade only observable artifacts. Report results over all assigned runs first, including dropouts and unverified cases. Report the verified subset separately and leave the promotion decision open if the evidence cannot establish isolation.
7. **Read every candidate output yourself** end to end. Compare to the judge's verdict. Disagreement means a model is biased or the rubric is ambiguous. When output quality is human-read prose or judgment, include blinded baseline-vs-variant pairs so the operator can judge quality directly. Synthesize.

**Isolated CLI runners (prevent host global skill contamination):**
When evaluating skills, host global skills (`ai-output-humanization`, `ponytail*`, `aws-*`, or a globally installed copy of the skill under test) can leak into blinded A/B arms. Run candidates in isolated per-arm CLI profiles pointing only at the sanitized working directory:

- **OpenCode V2:** set a fresh `HOME` and per-arm `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`, and `XDG_CACHE_HOME`. Supply only the approved model connection and experiment configuration. Run `opencode run --archived --format json --standalone -m <provider/model> "<prompt>"` from the arm's workspace. Confirm the active service and skill sources in that runtime and keep stdout as the JSONL trace.
- **Claude Code:** set an isolated `CLAUDE_CONFIG_DIR` per arm and run `claude -p --output-format stream-json --verbose "<prompt>"`.
- **Antigravity:** run `agy -p "<prompt>"` with explicit stdout and workspace artifact capture (Antigravity's shell sandbox blocks raw transcript reads under `~/.gemini/antigravity-cli/brain/`).

**Reply:** variant under test, checks and rubric, per-candidate notes, judge's verdict (if run), blinded pairs (when prose or judgment matters), your synthesis, and a recommendation for whether to promote, trim, or reject the variant.
