---
name: worktree
description: Use when the user asks to start or continue work in a dedicated Git worktree, or merge it back into main or master. Merge and push only when requested.
---

# Worktree

“Use worktree” creates one and iterates there. “…and merge” also lands it locally and cleans up. “…and push” also pushes the primary branch, never the task branch. “Squash and merge” implies cleanup too: once it is merged and any requested push succeeds, remove the worktree and branch. Honor these whether asked up front or later, and resume the same worktree for follow-ups.

## Start

- Primary branch: the requested one, else the remote default (`main` or `master`). Ask if ambiguous.
- Bare clone: `git worktree add --no-track -b <name> <name> <primary>` from the repo root. Regular clone: `../<name>`.
- Work from the absolute task path. Fix earlier task commits with `git commit --fixup=<sha>`.
- Without a merge request, stop and report the path, branch and checks.

## Merge

1. Commit the task worktree's changes. In the primary, uncommitted edits are fine unless they touch files the task changes; then stop. If the primary isn't checked out, add a worktree for it. Run `git pull --ff-only` there.
2. Land only logical commits, folding WIP, retries, fixups and review fixes into the change they belong to; keep tests with their code and independent changes apart. Either squash-rebase the task branch onto the primary (`GIT_SEQUENCE_EDITOR` with a prepared todo, or `--autosquash`) then `git merge --ff-only <name>` from the primary, or, for a single change, `git merge --squash <name>` and commit once. Never create a merge commit; if `--ff-only` fails, rebase again instead. If a conflict's intent is unclear, abort and ask. Rerun checks; don't land on failure.
3. Push only if asked, never with force, after checking the outgoing log holds only expected commits.
4. `git worktree remove <path>` and `git branch -d <name>`; force only for a squash-merged branch whose changes landed. Report landed commits, checks and push status.
