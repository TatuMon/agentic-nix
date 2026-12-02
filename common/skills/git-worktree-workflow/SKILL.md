---
name: git-worktree-workflow
description: >
  Create an isolated Git worktree for a dedicated task without disturbing the current checkout.
  Trigger: when the user asks to work on an issue or task in parallel, in a dedicated worktree,
  or in a separate Git environment or directory with equivalent intent.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.1"
---

# Git Worktree Workflow

## When to Use

- The user asks to work on an issue or task in a dedicated Git worktree.
- The user wants task work isolated in a separate directory or environment.
- The user asks to work on multiple repository tasks in parallel and the intent is filesystem and
  branch isolation, not merely parallel research or subagent execution.

## Critical Patterns

1. Never create the worktree immediately. First determine the proposed branch, remote base, and
   destination, show them to the user, and ask for explicit confirmation.
2. Stop after asking. Do not fetch, create a branch, create directories, or begin task work until
   the user confirms.
3. Do not switch branches, stash changes, pull, merge, reset, clean, or otherwise alter the current
   worktree. Uncommitted work in it must remain untouched.
4. Update remote references with `git fetch origin`, then create the dedicated branch directly from
   the latest `origin/main` or `origin/master`. No initial merge is needed.
5. Do not pass `--track` to `git worktree add`. Do not add `--no-track` either; leave Git's normal
   configuration in control of upstream setup.
6. Create the worktree beside the primary repository directory, never inside it:

   ```text
   ../<worktree-directory-name>
   ```

7. Normalize the directory portion derived from the branch by replacing `/` with `-`. Preserve the
    actual Git branch name unchanged. The directory name must include the numeric issue identifier.
    If the normalized branch already contains the issue number as a standalone numeric segment, do
   not add it again. Otherwise, prepend `issue-<number>-` to the normalized branch name. The
   resulting `<worktree-directory-name>` is `<repository-name>-<normalized-branch-name>`.
8. Determine the issue number from the user request or supplied branch. If it cannot be determined
   unambiguously, ask the user before proposing a branch or destination.
9. After creation, run all task-specific reads, edits, tests, and Git commands from the new worktree.
10. Never reuse, overwrite, force, remove, or repair an existing branch, directory, or worktree
   automatically. Report the collision and ask the user how to proceed.
11. This skill creates and selects the isolated workspace. If the user later requests a commit,
    push, or Pull Request, also load and follow `git-pr-workflow` from inside the new worktree.

## Discovery And Confirmation

Inspect without changing repository state:

```bash
git rev-parse --show-toplevel
git rev-parse --path-format=absolute --git-common-dir
git status --short
git remote get-url origin
git symbolic-ref --quiet --short refs/remotes/origin/HEAD
git worktree list --porcelain
```

Use the Git common directory to identify the primary repository directory and its name. Prefer the
branch identified by `origin/HEAD` when it is `origin/main` or `origin/master`. Otherwise, check for
`origin/main` and then `origin/master`. If neither exists, stop and ask rather than guessing.

Use a branch supplied by the user. If none was supplied, propose a concise dedicated branch from the
issue key and task type, following the repository's existing branch conventions when discoverable.

For issue `#1456` and branch `feat/issue-1456-international-clearances-list`, the normalized branch
already contains `1456`, so the destination is:

```text
../bduar_v4-feat-issue-1456-international-clearances-list
```

For issue `#1456` and branch `feat/international-clearances-list`, prepend the missing identifier:

```text
../bduar_v4-issue-1456-feat-international-clearances-list
```

Before confirmation, verify that the proposed local branch, destination directory, and worktree do
not already exist. Present the exact values and command, then ask one blocking confirmation:

```text
Repository: <repository-name>
Branch: <dedicated-branch>
Base: origin/<main-or-master>
Worktree: ../<worktree-directory-name>

Create this dedicated worktree?
```

## Commands

Only after explicit confirmation:

```bash
git fetch origin
git worktree add -b <dedicated-branch> \
  ../<worktree-directory-name> \
  origin/<main-or-master>
```

Example for repository `bduar_v4` and branch `issue/BDUAR-123`:

```bash
git fetch origin
git worktree add -b issue/BDUAR-123 \
  ../bduar_v4-issue-BDUAR-123 \
  origin/main
```

After creation, verify the new workspace without modifying the original one:

```bash
git -C ../<worktree-directory-name> status --short --branch
git worktree list
```

If `git fetch origin` changes which of `main` or `master` is valid, or if any collision appears
between confirmation and creation, stop and report it instead of substituting values silently.
