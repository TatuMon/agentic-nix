---
name: git-pr-workflow
description: >
  Prepare local changes for review through a safe Git workflow: branch, selective staging,
  conventional commit, push, and mandatory Pull Request. Trigger: when the user says
  "hacé el flujo Git", asks to commit/push/open a PR, or requests Git preparation for review.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0"
---

# Git Pull Request Workflow

## When to Use

- The user asks for the Git flow, a commit, a push, or a Pull Request.
- Local changes must be prepared for team review.

## Critical Patterns

1. Inspect before acting: run `git status`, inspect the diff, and review recent commits.
2. Never commit directly to a protected or shared branch such as `main`, `master`, or `develop`, unless the user explicitly ask for it.
   Create or use a descriptive feature/fix branch instead.
3. Stage only task-relevant files. Never use `git add .` or `git add -A` without first reviewing
   every included path.
4. If unrelated pre-existing changes exist, stop and report them before staging anything.
5. Use Conventional Commits and include AI attribution in every commit:

   ```text
   feat(scope): concise description

   Co-Authored-By: <your provider name> <your model name>
   ```

6. Push the branch and create a Pull Request. A PR is mandatory; a push alone does not complete
   the workflow.
7. The PR body must state what changed, why, validation performed, and any risks, limitations,
   or follow-up work.
8. Link the applicable issue truthfully:
   - `Closes #123` only when the PR fully resolves the issue and merging it should close the issue.
   - `Refers to #123` when the PR is related, partial, or requires further work.
   - Never use a closing keyword for partially resolved work.
9. Return the created PR URL.

## Guardrails

- Do not merge, rebase, force-push, delete branches, or close PRs without explicit user approval.
- Do not commit secrets, unnecessary generated files, or unrelated changes.
- Do not run a build after making changes unless the user explicitly requests it.
- Use the repository's configured PR client and destination branch. If either cannot be determined,
  report the blocker rather than guessing.

## Commands

```bash
git status
git diff
git log --oneline -10
git switch -c <type>/<short-description>
git add <reviewed-paths>
git commit -m "type(scope): description" -m "Co-Authored-By: AI <ai@users.noreply.github.com>"
git push -u origin <branch>
```
