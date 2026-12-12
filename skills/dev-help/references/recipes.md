# Prompts worth copying

Swap in the real paths, skills, and done checks. Informal wording works. These examples use slash commands where the harness supports them. In OpenCode V2, select `@skill-id` from the picker or explicitly request a `skill` tool load in a headless run.

## Understand

- `/dev-mode read <thread>. restate the underlying issue in your own words, in plain english.`
- `Read this thread and restate my goal and underlying problem in plain English. Do not edit files yet.`
- `/sharpen-prompt <the prompt you're about to send>`
- `/sound-smart <what you're building, in your own words>`
- `/dev-mode investigate why <symptom>. give me what we know, what data you used, and your best hypotheses. don't change any code yet.`
- `/code-recon <subsystem>. how does it work?` (then `/why <symbol or change>. why did it break recently?`, or `/school-me <subsystem>` for both in one turn)
- `/why <symbol, PR, or issue>. trace its history through commits and review threads. stay read-only.`
- `/jog-my-memory my work on <topic> from last week, then read <issue>.`
- `/school-me why you implemented it this way and not <other way>. what did you trade off?`
- `/dev-mode take over this branch. read the decision log, find what's done, and continue. don't redo finished work.`

## Build

- Bug: `/dev-mode <symptom>. repro first, then fix and verify.`
- Bug in an app: `/dev-mode repro this with /verify-<app>. if it repros on main, fix it and show me a video as proof.`
- Bug with a cheap test: `/dev-mode repro <bug> first. if there's a cheap test path, /tdd it. then fix and rerun.`
- Feature: `/dev-mode add <behavior>. <current output> stays byte-identical. verify both.`
- Infra: `/dev-mode update the reverse proxy role for my homelab. render with the fixture inventory, diff the config, and report rollback steps. keep it local.`
- Refactor: `/dev-mode move <code> into one module, zero behavior change. record the current output first and prove it's unchanged after.`
- Perf / Forensics: `/dev-mode <operation> takes <time> on <fixture>. trace it, fix the measured cause, show me before and after.` (or `/dev-mode diagnose this cpuprofile / live spin read-only, no fix yet.`)
- Benchmark check: `/sniff-test vet this before/after benchmark and name the real limiter before we trust the number.`
- Verifier: `/make-verifier generate an offline/read-only verify-<app> skill for this repo and prove one mapped feature end to end.`

## Design and plan

- `/interrogate <rough feature idea, architecture, or plan>`
- `/dev-mode prototype a few options for <feature>. take screenshots or videos for me to compare.`
- `/dev-mode we need <feature>. /architect it first, and answer open questions with prototypes. let me review before proceeding.`
- `/dev-mode write a tutorial for how i would use <new package> first. then /school-me why it beats the current one.`
- `/war-game give a second opinion on this thread and our approach.`
- `/dev-mode turn this design into a plan. small PRs, each with its own verification steps.`
- `/dev-mode plan the migration of <library> to <target>. small verifiable PRs. the result must match the original exactly, bugs included.`

## Review and ship

- `/break-this the whole branch. report concrete failures and downstream risks. say which you reproduced. don't edit the branch.`
- `/blast-radius <diff or PR>. trace downstream risks. run local checks where possible and flag unverified assumptions.`
- `/kill-comments audit comments and lint or compliance suppressions in this diff via a fresh reviewer and fix root causes.`
- `/prune-rules <dir or repo>. encode enforceable rules in code or lints, delete dead prose, and run blinded ablation on survivors.`
- `/mistake-proof scan recent commits and review comments for recurring mistakes and encode the top classes in architecture, types, lints, or tests.`
- `/fan-out check every package under <dir> against its check script. one worker per package. one report.`
- `/dev-mode open the PR. small ordered commits, evidence in the description.`
- `/dev-mode babysit this PR. get it green.` For status only: `/dev-mode check on PR <number>. anything outstanding?`
- `/dev-mode land the stack.`

## Away and back

- `/dev-mode I'm stepping away. <goal> in a fresh worktree off <base>. done means <checks>. keep a decision log and commit locally. stop after two hours or when blocked.`
- `/dev-mode pause safely. stop at a clean boundary, commit a wip checkpoint, and write a scrubbed resume note.`
- `/paper-trail catch me up on what you did last night.` Read its Attention section first.
- `/sitrep catch me up on this chat since my last message and list every decision waiting on me.`
- `/dev-mode autopilot these changes in stack mode for up to two hours. verify locally and hand off drafts.`
- `/dev-mode full autopilot on github.com/<owner>/<repo>. I grant merge for PRs 12 and 13 only after independent verification and green CI. stop after one hour or if another write is needed.`
- `/postmortem capture what we learned so the next run doesn't repeat it.` Approve only edits that change a future decision.
- `/speak-human restate the last reply in plain words.`
- `/terse-mode switch chat replies to terse telegraphic mode.` (optional: `/terse-mode lite` or `/terse-mode ultra`; say `normal mode` to stop)
