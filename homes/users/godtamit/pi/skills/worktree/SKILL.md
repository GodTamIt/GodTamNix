---
name: worktree
description: Use when the user asks to start or continue work in a dedicated Git worktree, or merge it back into main or master. Merge and push only when requested.
---

# Worktree

“Use worktree” creates one and iterates there. “…and merge” also lands it locally and cleans up. “…and push” also pushes the primary branch, never the task branch. Honor these whether asked up front or later, and resume the same worktree for follow-ups.

## Start

- Primary branch: the requested one, else the remote default (`main` or `master`). Ask if ambiguous.
- Bare clone: `git worktree add --no-track -b <name> <name> <primary>` from the repo root. Regular clone: `../<name>`.
- Work from the absolute task path. Fix earlier task commits with `git commit --fixup=<sha>`.
- Without a merge request, stop and report the path, branch and checks.

## Merge

1. Require both worktrees to be clean; stop on unrelated edits. If the primary isn't checked out, add a worktree for it. Run `git pull --ff-only` there.
2. Squash-rebase the task branch onto the primary so it lands as logical commits: fold WIP, retries, fixups and review fixes into the change they belong to and keep tests with their code, but don't merge independent changes into one. Use `GIT_SEQUENCE_EDITOR` with a prepared todo (or `--autosquash`). If a conflict's intent is unclear, abort and ask. Rerun checks; don't merge on failure.
3. From the primary, `git merge --ff-only <name>`. Push only if asked, never with force, after checking the outgoing log holds only expected commits.
4. `git worktree remove <path>` and `git branch -d <name>`, never forced. Report landed commits, checks and push status.
