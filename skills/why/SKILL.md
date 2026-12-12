---
name: why
description: "Trace why code was built this way from Git history, PRs, and incident records. Use for /why."
disable-model-invocation: true
---

# Why

Answer from the record, not the code: read the commits and PR discussions that introduced the target and each later change, and other sources if the trail is thin. Cite what the authors wrote, mark your own inferences as inferences, and say what the record does not answer.

Stay read-only within the caller's workspace, target, and allowed sources under [Safety Gates](../dev-mode/references/safety-gates.md). Start with local `git log -S` or `-L`, commit trailers, and decision records. Resolve the forge and review repo per [Open PR](../dev-mode/playbooks/open-pr.md). For permitted network reads, use the project's review and issue tools, such as `gh pr list --search <sha>` and `gh pr view` on GitHub. Consult a connected vault only within scope. Call out gaps in the permitted record.
