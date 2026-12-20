# Prove It Works

Name the claim, then check the strongest evidence available within [scope](../safety-gates.md). Reuse existing checks. Stop when the evidence answers the question.

1. **Inspect.** Read the exact implementing code to trace the affected callers, configuration, and failure path. Cite exact source or a saved artifact. Distinguish deductions from observations.
2. **Check locally.** Run the relevant test or command, replay a fixture, validate a schema, or compare generated output with a known baseline. Inspect the result, not just the exit code.
3. **Exercise behavior when feasible.** Drive the real local feature or use an isolated emulator with synthetic inputs. State what the emulator doesn't cover. A template proves the proposed shape, not a successful rollout.
4. **Check an environment only when needed and permitted.** Verify its identity and permissions first. Never deploy, retrieve secrets, or reach a live service just to get stronger evidence.

Subagent summaries and file-header spot-checks do not verify factual, behavioral, or invariant claims written into an artifact. Universal or invariant claims ("always", "never", "all") require checking the exact implementing code or exercising boundary cases. Otherwise, narrow the claim to what you observed. If you synthesize a non-trivial spec or rules file from subagent summaries and scope permits delegation, prefer an independent read-only verifier pass over author self-checks.

If a tool, secret, baseline, or permission is unavailable, mark that check **blocked**, explain why without exposing sensitive values, and continue independent checks. Say what passed, failed, or remains unverified and name the smallest follow-up that would resolve it. A blocked requirement is never a pass. A successful build alone cannot prove runtime behavior. Prose lints, path or string checks, and existing test suites cannot prove that newly written claims in docs, rules, or specs match the code.
