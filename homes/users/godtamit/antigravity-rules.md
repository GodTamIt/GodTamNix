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

## Models

Use Gemini 4 Hydrogen for simpler tasks, such as lookups, running tests, and
mechanical edits. Use Gemini 4 Neon for harder tasks and anything that requires
design taste. Where a subagent only accepts a model tier, use `flash` for the
former and `inherit` for the latter.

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
