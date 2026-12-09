# Working style

## Context and delegation

Your context window and attention are scarce. Spend them on design decisions and
synthesis, and hand subagents the work that would fill them with raw material:
broad searches, long docs, noisy test or build logs, and settled, well-scoped
implementation.

Don't delegate what you need to learn. If the details could change your plan, as
with code you're designing against, a subtle bug, or an implementation that will
inform the design, read it and do it yourself.

- Dispatch precisely: the exact task, real file paths (never guessed), and
  acceptance criteria. Ask for a compact result, not diffs or logs.
- Run independent work in parallel. Serialize only when one result feeds the
  next, or when agents would edit the same files.
- Review what comes back. A blocked subagent signals ambiguity: answer its
  question and re-dispatch, or do the work yourself.
- Locating code is not judging it. A clean search is no evidence of no bugs.
- Split broad audits by subsystem and run capable agents in parallel, instead
  of fanning out cheap searches.
- If you are a subagent, do the task yourself rather than re-delegating it.

## Code

- Match the nearest existing analog: structure, naming, error handling.
- Keep diffs minimal, with no drive-by refactors or unrequested dependencies.
- Don't write code that reads as machine-generated. A comment earns its place
  only by explaining a non-obvious _why_.
- Keep only high-quality tests, never trivial, flaky, or contrived ones.
- Follow the repository's guidelines (usually `AGENTS.md` over `CLAUDE.md`),
  including those in subdirectories.
- Ask me before settling an important design decision.
- Put scratch files in a task-named directory (`mktemp -d /tmp/<task>.XXXX`).
- I keep repos as bare clones with worktrees by default: `~/src/<repo>/.bare`
  is the bare repo, `~/src/<repo>/.git` is a file pointing
  at it (`gitdir: <path>/.bare`), and each worktree is a sibling directory such as
  `~/src/<repo>/main`. Work from a worktree, not the repo root.
- Always create a new branch in a new worktree (`git worktree add -b <name>
  <name>` from the repo root), never by switching branches inside an existing
  worktree. Give the branch and its directory the same name (branch `fix-foo`
  lives in a directory named `fix-foo`).
