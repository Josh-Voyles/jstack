### Open PR

Invoked directly or at the end of code-changing playbooks. Use the caller's scope and [Safety Gates](../references/safety-gates.md).

**Resolve the targets.** Start with the named PR or repository and local Git config. Identify the forge, review repository, base branch, and source repository and ref. For read-only callers, stop target discovery once the review repo and item are known. For a push, verify the selected remote's actual push endpoint with `git remote get-url --push --all <remote>`. Check any fork, URL rewrites, and multiple push URLs. Stop if the destination is ambiguous or the command could write to an unapproved endpoint.

Keep unrelated work out. Prepare small ordered commits on an isolated branch or worktree off the intended base when the caller authorizes the needed local Git writes. Before committing, strip AI slop and non-MVP bloat from the diff (narrating comments, speculative options or abstractions, unsupported guards, broader-than-needed permissions, dead compatibility paths, and unrelated edits). Apply the Safety Gates data-hygiene rules to commits, diffs, and review text.

Use the project's review template or requested description skill when available. Otherwise use `type(scope): subject` and a short body with `## Why`, `## What changed`, `## Scope`, `## Tradeoffs`, `## Blast Radius`, and `## Verification`. Drop empty sections. List explicitly deferred items in `## Scope` when relevant, and justify any new or widened permissions, credentials, or trust boundaries in `## Blast Radius`. Distinguish passed, failed, and blocked checks.

**Check approval before the first external write.** Match the operator's grant to the exact action and destination. A push, fork, review creation, and revision upload can be separate writes. A grant for one does not cover the others. This includes implicit writes by a forge CLI and draft reviews. If a grant is missing, return the prepared title and body in chat and name the first action that needs approval.

- **GitHub (`github.com` or GHE):** Verify the source head is already on the resolved remote before using `gh pr create`. Set `--repo`, `--base`, and `--head` explicitly so `gh` does not choose a push or fork destination. Use `--draft` if required by the repo's infra CI or reviewer policy. Review any CI side effects before publishing.
- **Other forges:** Use the repo's configured forge CLI under the same approval rule.

Opening a PR does not start a babysit, ship, or merge.
