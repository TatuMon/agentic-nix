---
description: Clean up worktrees and their branches without losing pending work
---

Load the `worktree-cleanup` skill and follow its procedure to clean up worktrees in the specified repository or the current repository.
Automatically remove only candidates that pass all its safety checks. Preserve and report any uncertain cases.
The skill is the source of truth for the procedure.
When finished, show the table of all worktrees that were not removed, including their unpushed commits, uncommitted files, and reason for keeping them, according to the skill's reporting rules.

Repository or additional user context: $ARGUMENTS
