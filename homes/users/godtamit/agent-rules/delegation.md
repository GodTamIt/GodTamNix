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
