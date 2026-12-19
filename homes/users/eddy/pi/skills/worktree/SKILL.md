---
name: worktree
description: Use when the user asks to start or continue work in a dedicated Git worktree, or merge it back into main or master. Merge and push only when requested.
---

# Worktree

- **“Use worktree”** creates a worktree and leaves it open for iteration. If there's no task yet, report the branch and path and stop.
- **“Use worktree and merge”** also lands the finished task locally and cleans up.
- **“Squash and merge”** implies cleanup too: once the task is merged and any requested push succeeds, remove the worktree and branch.
- **“Use worktree and merge and push to main”** also pushes the primary branch, never the task branch.

Honor merge and push requests given up front or later. When authorized up front, finish without asking again unless blocked. Resume the same worktree for follow-ups. If the task is already merged and the user asks to push, verify the outgoing commits and push the primary branch without recreating the worktree.

## Start and iterate

1. Inspect `git worktree list --porcelain`, local branches and remotes. Use the requested primary branch, otherwise the remote's default (`main` or `master`) or the sole local match. Ask if ambiguous. Don't assume a bare clone has remote-tracking refs.
2. Use the requested name or choose a short, unused, hyphenated task name. In a bare clone, run `git worktree add --no-track -b <name> <name> <primary>` from the directory containing `.bare` and the `.git` pointer. Every worktree directory must match its branch name. In a regular clone, put the new worktree beside the checkout (`../<name>`). Never switch branches in the original checkout or copy unrelated changes into the task.
3. Use the absolute task path for edits, commands, checks and delegation across turns. Keep distinct changes in separate commits. For corrections to an existing task commit, use `git commit --fixup=<sha>` so the correction folds into the right change later.
4. Without a merge request, stop here. Report the worktree path, branch and checks. Leave the primary branch and remote untouched.

## Merge when requested

1. Confirm the task and primary paths and branches. If the primary isn't checked out, add its own worktree (`git worktree add <primary> <primary>` from the bare clone root). Review the task diff and commit only task changes, leaving the task worktree clean. Uncommitted edits in the primary are fine unless they touch files the task changes; stop then, or for an in-progress Git operation.
2. In the primary worktree, identify its upstream remote (otherwise the unambiguous project remote). Run `git pull --ff-only <remote> <primary>`. Stop on failure or divergence. Before a requested push, check `git log --oneline FETCH_HEAD..HEAD` and ask before publishing unrelated local commits.
3. In the task worktree, review `git log --reverse --oneline <primary>..HEAD` and the diff. Rewrite only this task's private commits. Keep one commit per logical change; fold retries, review fixes and WIP into the changes they belong to. Keep tests with the behavior they cover. Don't flatten independent changes into one squash.
4. For an already organized series with optional fixups, run `GIT_SEQUENCE_EDITOR=: git rebase -i --autosquash --no-update-refs <primary>`. Otherwise supply a reviewed rebase todo via a temporary sequence editor, grouping related commits with `fixup` or `squash`. Resolve only clear conflicts; if intent is uncertain, abort the rebase and ask. Review the resulting history and diff against the updated primary and rerun relevant checks. Don't merge if checks fail.
5. From the primary worktree, run `git merge --ff-only <name>` (or, for a single logical change, `git merge --squash <name>` and commit once) and verify `HEAD`'s tree equals the tested task tip's. Never create a merge commit; if the primary moved, refresh, rebase and verify again. Only if requested, run `git push <remote> <primary>` without force. On failure, keep the worktree and branch and report exactly what landed locally.
6. After the merge and any requested push succeed, confirm the task worktree is still clean and has no local files worth keeping. From the primary worktree, run `git worktree remove <task-path>` then `git branch -d <name>`. Force branch deletion only for a squash-merged branch whose changes landed; never force worktree removal. Report the landed commits, checks, push status and anything left behind.
