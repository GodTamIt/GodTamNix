## Models

I want you to delegate to subagents, and to set both `model` and
`reasoning_effort` on every spawn. Choose them by the difficulty of the task.
Overrides require `fork_turns: "none"`, so make each message self-contained.

| Task | `model` | `reasoning_effort` |
| --- | --- | --- |
| Running tests, lint, and builds; mechanical edits; simple lookups | `gpt-6-luna` | `medium` |
| Broad code exploration, tracing, doc and web research | `gpt-6-luna` | `high` or `xhigh` |
| Most coding | `gpt-6.2-sol` | `medium` or `high` |
| Design, review, bug hunts, difficult or high-risk changes | `gpt-6.2-sol` | `high` or `xhigh` |
| Only what Sol has tried and failed to solve | `gpt-6.2-astra` | `high` or `xhigh` |

Use Astra very sparingly: difficulty alone doesn't justify it. Escalate after
Sol at `xhigh` is stuck, and tell Astra what was already tried. Don't use other
models, or `max` or `ultra` effort, unless I ask.
