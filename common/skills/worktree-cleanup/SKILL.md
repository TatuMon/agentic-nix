---
name: worktree-cleanup
description: >
  Safely remove unused Git worktrees and their local branches, automatically only
  when no pending work is found. Trigger: worktree cleanup, limpiar worktrees,
  eliminar worktrees inactivos, or /worktree-cleanup.
license: Apache-2.0
metadata:
  author: "tatumon"
  version: "1.1.0"
---

# Worktree Cleanup

## Critical Patterns

- A cleanup request authorizes automatic removal only of candidates that pass ALL
  checks below. Do not request an additional blanket confirmation for those candidates.
  Creating or loading this skill alone does not authorize executing cleanup.
- Never equate age, a closed PR, a missing upstream, or a clean tracked diff with
  absence of pending work. Prove both filesystem cleanliness and commit integration.
- Preserve the main worktree, the session's current worktree, the explicitly
  targeted repository worktree, protected branches, locked worktrees, and any
  worktree known to be in use by a task, session, or process. Do not terminate tasks.
  Do not claim Git can prove that no other session uses a directory.
- Never force removal or branch deletion. Never run `git clean`, `reset`, `stash`,
  `rm -rf`, remote branch deletion, or unrelated Git maintenance.
- Remove the worktree FIRST, then attempt to delete its local branch. These are
  not atomic operations. If either fails, stop the deletion batch and report the
  exact remaining state; do not force, recreate, or conceal a partial result.
- Keep the session cwd unchanged. Use absolute paths and per-command workdir or
  `git -C`. Never change the current checkout or run builds.
- Limit cleanup to registered worktrees of ONE identified Git common directory.
  Do not scan sibling directories for deletion or delete standalone branches.

## Discovery

1. Resolve the requested repository, or use the current repository. If neither
   resolves unambiguously, ask for its path and STOP. A workspace may contain
   multiple repositories; never choose one silently.
2. Inspect repository identity, common directory, configuration/instructions,
   remotes, and worktrees. Parse porcelain records safely (prefer `-z`), preserving
   spaces and special characters. Shell-quote every path and ref argument.
3. Identify the main worktree and the session/target worktrees independently.
   Preserve all of them, even when cleanup is invoked from a linked worktree.
4. Identify the integration base from repository policy and the remote default
   branch. Preserve that branch, main/master, release branches and any configured
   protected branches. If remote, base or protection policy is ambiguous, ask and
   STOP before deletion. Do not assume `origin/main` for every repository.
5. Refresh the selected remote with `git fetch <remote>` (no prune). If refresh
   fails, report it and do not delete anything based on stale integration evidence.
6. Record each candidate's absolute path, branch ref, HEAD OID, base ref/OID,
   status and exclusion reason. Inspect stashes: if their ownership cannot be
   disambiguated, preserve potentially affected candidates for user review. Do not
   apply or drop stashes. Never treat an inspection error as a clean result.

## Eligibility: ALL Checks Must Pass

| Check | Required outcome |
| --- | --- |
| Identity | Existing registered linked worktree in the selected common directory, on an unprotected local branch. |
| Activity | Not main, session cwd, target, locked, or known active. No unresolved evidence of concurrent use. |
| Files | No staged/unstaged changes, conflicts, untracked OR ignored files, including ignored build output or local configuration. |
| Operations | No merge, rebase, cherry-pick, revert, bisect or sequencer operation in progress. |
| Nested work | No submodules or nested repositories whose contents could be removed; uncertain filesystem contents block deletion. |
| Commits | Branch tip is an ancestor of the freshly fetched integration base (`git merge-base --is-ancestor`). |
| Consistency | Worktree HEAD still equals the recorded branch tip; no other registered worktree uses that branch. |

Use status including ignored files and submodule visibility. Inspect Git operation
paths via `git rev-parse --git-path`, not an assumed `.git/` directory: linked
worktrees have a `.git` file. Check the filesystem for nested repositories and
submodules in addition to status; a clean status is not sufficient by itself.

If ancestry fails, preserve BOTH directory and branch. Squash/rebase merges may
be integrated semantically without ancestry; report them for a user decision,
never infer permission to delete from a PR state or patch similarity alone.
Missing directories, detached HEADs and stale registrations also require review;
do not automatically prune or repair them.

## Execution And Reporting

1. Show a brief inventory with automatic candidates and preserved items/reasons.
   This is a notification, not a blocking question for verified-safe candidates.
2. Immediately before each removal, repeat safety checks and compare recorded
   HEAD, branch tip and base OIDs. If state changed, stop and re-evaluate; prior
   checks are not a concurrency lock. Never promise zero race risk.
3. Run `git worktree remove <absolute-path>` without force. On failure, stop:
   do NOT attempt branch deletion for that worktree.
4. After successful removal, verify the branch tip is unchanged and still meets
   the integration check, then run `git branch -d -- <branch>`. Git may refuse
   because its upstream/HEAD checks differ from the selected integration base;
   do not bypass this with `-D` or low-level ref deletion.
5. If branch deletion fails, report that the directory is gone and the branch
   remains, with its name/OID and failure reason. Stop the deletion batch and
   produce the final report before asking what to do.
6. Verify remaining worktrees and branch refs. Report removed pairs, partial
   results, and preserved pairs with reasons. Do not call a batch fully successful
   without verifying both removals. Always include the final table below, even
   when no worktrees were removed or deletion stopped on a failure.
7. Only after completing safe cleanup, ask a single blocking question for
   decisions about preserved worktrees, if needed. STOP after asking. A vague
    "clean everything" is not permission to discard identified pending work.

## Final Table: Remaining Worktrees

Re-enumerate registered worktrees after cleanup. Include EVERY remaining worktree,
including the main/current/protected ones, and registrations with missing paths.
Use this Markdown table in the final response, before any blocking question:

| Worktree | Rama | Commits sin pushear | Archivos sin commitear | Motivo de conservación |
| --- | --- | ---: | ---: | --- |

- **Commits sin pushear**: count commits reachable from the local branch tip but
  not its configured upstream with `git rev-list --count '<upstream>..HEAD'`
  from that worktree. Resolve its actual upstream, never substitute the integration
  base. Refresh that upstream's remote without pruning before counting (reuse the
  earlier fetch if it covered that ref). If no upstream exists, it is missing,
  fetch fails, HEAD is detached, or inspection fails, show `N/D` and explain why.
  This metric means ahead of the configured upstream, not absent from every remote.
- **Archivos sin commitear**: use
  `git status --porcelain=v1 -z --untracked-files=all --ignore-submodules=none`.
  Count each status entry once, including staged/unstaged modifications,
  additions, deletions, conflicts and untracked files. A file changed in both index
  and working tree counts once; rename/copy source-path records are not extra
  files. Parse NUL-delimited records correctly, not line counts. Submodule entries
  count once at the parent level; do not claim recursive nested-file counts.
- Ignored files are excluded from this displayed file count, but still block
  automatic removal under the eligibility checks. Explain that distinction in
  the preservation reason when relevant.
- A missing/unreadable directory or failed status query means `N/D`, NEVER zero.
  Escape Markdown delimiters/newlines in paths and branch names for a valid table.
- If no worktrees remain, keep the table header and state that none remain; do
  not invent rows. Report orphaned branches from partial removal separately,
  since their worktree directory was already removed.
- These are informational metrics, not replacements for deletion safety checks:
  zero unpushed commits does not prove integration into the base branch.

## Commands

Examples only: substitute discovered values, quote them, and inspect exit codes.
Ancestry exit code 1 means not integrated; other failures mean unknown/error.

```bash
git -C "$repo" rev-parse --show-toplevel
git -C "$repo" rev-parse --path-format=absolute --git-common-dir
git -C "$repo" worktree list --porcelain -z
git -C "$repo" remote -v
git -C "$repo" symbolic-ref --quiet "refs/remotes/$remote/HEAD"
git -C "$repo" fetch "$remote"
git -C "$repo" stash list
git -C "$path" status --porcelain=v1 -z --untracked-files=all --ignored=matching --ignore-submodules=none
git -C "$path" rev-parse HEAD
git -C "$repo" rev-parse --verify "refs/heads/$branch"
git -C "$repo" merge-base --is-ancestor "$tip_oid" "$base_oid"
# Only after every eligibility check and immediate revalidation:
git -C "$repo" worktree remove "$path"
# Only after successful removal and branch revalidation:
git -C "$repo" branch -d -- "$branch"
git -C "$repo" worktree list --porcelain -z
```
