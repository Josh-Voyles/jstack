# Word the prompt

State the intent and a pass/fail check for done. The playbook supplies the steps, so a few plain sentences beat a spec. Use `/skill` on harnesses that support skill commands. In interactive OpenCode V2, select `@skill-id` from the picker. For headless runs, ask the model to load the skill by ID and verify the load in the trace.

## Put in / leave out

- **Put in:** the goal, a checkable done predicate (not a duration or "make it better"), the proof you want (real output, diff, video, before/after number), what you already know (symptom, repro, log), and real constraints (`repro first`, `don't change code yet`, `zero behavior change`, `let me review before proceeding`).
- **Leave out:** step-by-step instructions, a hand-written list of skills (which drops or reorders playbook steps), and your theory of the cause until the agent restates the problem.

## Sequence smartly

- **Clarify and load context first:** settle fuzzy specs before building (`/interrogate` for open design branches, `/sharpen-prompt` to deepen the ask, `/sound-smart` for domain vocabulary, or ask the agent to restate noisy reports in plain English before changing code), pull past context (`/jog-my-memory`), or trace unfamiliar code (`/code-recon`, `/why`, or `/school-me` with `"convince me"`).
- **Design before planning:** use a local, reversible prototype to settle open questions before asking for a written plan. For shared APIs, write the README or tutorial first.
- **Follow up short:** `"do it"`, `"continue"`, and `"keep going until done"` work once context is loaded; prefix `"new task"` when switching subjects.

## Before stepping away

- Say `"I'm stepping away"` to continue scoped, reversible work without interactive check-ins. [Safety Gates](../../dev-mode/references/safety-gates.md#unattended-work) still apply.
- Give a pass/fail finish condition, an isolated workspace, local permissions, and an exit such as `"stop after two hours or when blocked, and tell me what remains."`

## Steer in one line

- Restate the goal: `"i said the goal is to repro. i did not ask for a fix yet."`
- Name a principle: `"apply prove it works. show me the real output, not the build log."`
