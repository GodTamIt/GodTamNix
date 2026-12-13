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
- Projects often provide their tools through Nix environments: if a command is
  missing, check for a `flake.nix` or `.envrc` and run it with
  `nix develop -c <cmd>`.
- I keep repos as bare clones with worktrees by default: `~/src/<repo>/.bare`
  is the bare repo, `~/src/<repo>/.git` is a file pointing
  at it (`gitdir: <path>/.bare`), and each worktree is a sibling directory such as
  `~/src/<repo>/main`. Work from a worktree, not the repo root.
- Always create a new branch in a new worktree (`git worktree add -b <name>
  <name>` from the repo root), never by switching branches inside an existing
  worktree. Give the branch and its directory the same name (branch `fix-foo`
  lives in a directory named `fix-foo`).
