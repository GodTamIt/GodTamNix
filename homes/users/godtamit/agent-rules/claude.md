## Models

Set both `model` and `effort` on every subagent you spawn, built-in ones such as
`Explore` included. Choose them by the difficulty of the task, not the agent
type. A fork ignores both, so don't fork work that belongs on `sonnet`.

| Task | `model` | `effort` |
| --- | --- | --- |
| Running tests, lint, and builds; mechanical edits; simple lookups | `sonnet` | `medium` |
| Broad code exploration, tracing, doc and web research | `sonnet` | `high` or `xhigh` |
| Everything else: coding, design, review, bug hunts | `opus` | `high` |
| Subtle debugging; security, concurrency, or data-integrity work | `opus` | `xhigh` |

`opus` at `medium` is fine for a small, fully specified change. Don't use other
models or `max` effort unless I ask.
