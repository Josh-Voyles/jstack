### Open PR

Invoked directly or at the end of code-changing playbooks. Use the caller's scope and [Safety Gates](../references/safety-gates.md).

**Resolve the targets.** Start with the named CR/PR or repository and local Git config. Identify the forge, review repository, base branch, and source repository and ref. For read-only callers, stop target discovery once the review repo and item are known. For a push, verify the selected remote's actual push endpoint with `git remote get-url --push --all <remote>`. Check any fork, URL rewrites, and multiple push URLs. Stop if the destination is ambiguous or the command could write to an unapproved endpoint.

Keep unrelated work out. Prepare small ordered commits on an isolated branch or worktree off the intended base when the caller authorizes the needed local Git writes. Before committing, strip AI slop from the diff (narrating comments, unsupported guards, dead compatibility paths, and unrelated edits). Apply the Safety Gates data-hygiene rules to commits, diffs, and review text.

Title: `type(scope): subject`, naming a real symbol when one carries the change. Body: a one-minute briefing under 40 lines with these `##` headings in order, dropping empty ones: `## Why`, `## What changed`, `## Scope`, `## Tradeoffs` (only rejected alternatives a reviewer would otherwise ask about), `## Blast Radius`, `## Verification`.

**Check approval before the first external write.** Match the operator's grant to the exact action and destination. A push, fork, review creation, and revision upload can be separate writes. A grant for one does not cover the others. This includes implicit writes by a forge CLI and draft reviews. If a grant is missing, return the prepared title and body in chat and name the first action that needs approval.

- **`code.amazon.com`** (`git.amazon.com` or `ssh.git.amazon.com`): run the repo's allowed local build/test gates before using `cr` to create a review or `cr -r <CR-ID>` to upload a revision. Use the configured draft workflow when appropriate.
- **GitHub (`github.com` or GHE):** Verify the source head is already on the resolved remote before using `gh pr create`. Set `--repo`, `--base`, and `--head` explicitly so `gh` does not choose a push or fork destination. Use `--draft` if required by the repo's infra CI or reviewer policy. Review any CI side effects before publishing.
- **AWS CodeCommit** (`git-codecommit.*.amazonaws.com`, including GovCloud `us-gov-*`): apply the AWS prechecks in Safety Gates before authorized access to CodeCommit, including a push or `aws codecommit create-pull-request`.
- **Other forges:** Use the repo's configured forge CLI under the same approval rule.

Opening a CR or PR does not start a babysit, ship, or merge.
