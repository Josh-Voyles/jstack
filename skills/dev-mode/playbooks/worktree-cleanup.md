### Worktree and cache cleanup

1. **Snapshot and audit.** Record `df -h /` and run [`../scripts/worktree-audit.sh`](../scripts/worktree-audit.sh) `[-b <base-ref>] [repo-path]`. Choose the actual landing branch. The default is cached `origin/HEAD`, then `origin/main`, `origin/mainline`, or `origin/master`. The audit reports the pinned base commit, each exact worktree path and HEAD, and the local state. Add `--fetch` to refresh the selected `origin` tracking ref or `--forge` to query the GitHub repository identified by `origin` only with explicit authorization for that action and repository. A branch-name PR match is advisory, including a merged match.
2. **Verify usage.** Cross-check active and pinned chats and any worktrees they use for repros or parallel work. Check `verify-recent-chat` rows and gaps in session evidence using [Transcript Lookup](../references/transcripts.md) or the operator's confirmation. Check CR/PR state from authorized evidence. A skipped or unavailable lookup does not establish that there is no open CR or PR.
3. **Hold anything uncertain.** `safe` means Git found the exact worktree HEAD in the pinned base's ancestry and the checkout passed the local state check. It is an audit result. Keep `hold-wip`, `hold-scratch`, `hold-ignored`, `hold-open-pr`, `review`, and unresolved `verify-recent-chat` rows. Show the blocking state, including clean branches with unlanded commits and any prior detached work you find. `ignored:N` counts Git's compact entries, which can include whole directories. Report `prunable` registrations as missing.
4. **Get exact approval.** Follow [Safety Gates](../references/safety-gates.md). Ask for explicit approval to remove each named absolute path at its reported HEAD and landing base. Include the state and usage evidence in the request. Handle any recovery or deletion of held files under its own exact authorization.
5. **Recheck and remove each approved path.** Rerun the local audit against the approved base. Verify the path is still the same unlocked registration, the HEAD is unchanged and still an ancestor of the current base, and the worktree is idle. Stop on any change, error, or missing evidence. Immediately before removal, require this status check to exit zero with no output:

   ```bash
   git -C "$path" -c core.fsmonitor=false -c core.untrackedCache=false --no-optional-locks \
     status --porcelain=v1 --untracked-files=normal --ignored=matching --ignore-submodules=none
   ```

   Keep the `--ignored=matching` check even with ordinary removal. In an isolated Git 2.54 fixture, ordinary removal refused locked and untracked worktrees but deleted an ignored note. Run `git -C "$repo" worktree remove -- "$path"` on the exact approved path. Leave it alone if Git refuses. Do not force removal, prune registrations, or recursively delete a leftover path.
6. **Build artifacts and caches.** Inspect remaining space use before proposing cleanup, including `cdk.out/`, Docker or Podman caches, `.venv/`, `node_modules/`, and package caches. Delete only the exact paths or cache items the operator explicitly authorizes.

This is the one playbook that deletes user state with no code review to catch a slip, so the gates above are the review.

**Reply:** Report `df -h /` before and after, the worktrees removed, and a one-line reason for each held or missing path.
