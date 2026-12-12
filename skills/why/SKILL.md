---
name: why
description: "Trace why code was built this way from git, CR/PR, and incident records. Use for /why."
disable-model-invocation: true
---

# Why

Answer from the record, not the code: read the commits and CR/PR discussions that introduced the target and each later change, and other sources if the trail is thin. Cite what the authors wrote, mark your own inferences as inferences, and say what the record does not answer.

Stay read-only within the caller's workspace, target, and allowed sources under [Safety Gates](../dev-mode/references/safety-gates.md). Start with local `git log -S` or `-L`, commit trailers (`cr.amazon.com/r/...`, `CR-`, `SIM`/`TT`), and ADRs. Resolve the forge and review repo per [Open PR](../dev-mode/playbooks/open-pr.md). If network reads are allowed, check `cr`, SIM, or the internal wiki on Amazon, or use `gh pr list --search <sha>` and `gh pr view` on the resolved GitHub repo. Consult a connected vault only within scope. Call out gaps in the permitted record.
