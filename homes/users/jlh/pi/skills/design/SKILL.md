---
name: design
description: Design, implement, or critique a user interface as a coherent experience across screens, states, and viewport sizes.
---

Start with the user's main task. Inspect the existing product, nearby screens, and shared components. Identify what should draw attention first and which action should feel obvious.

Choose one visual direction for the whole flow. Reuse the product's typography, spacing, colors, controls, and interaction patterns. Where the product leaves room for interpretation, make a deliberate choice and carry it through related screens. Flag any decision that changes product scope or behavior.

For implementation, follow the interaction through loading, empty, error, and success states where relevant. Check keyboard focus, contrast, and how the layout adapts to narrow screens and long content.

For web UI, use `agent_browser` when available to walk the flow and inspect screenshots at representative sizes. Compare related screens side by side for inconsistent hierarchy, alignment, or behavior. Say what you couldn't verify.

For critique, leave the implementation untouched. Prioritize concrete problems by their effect on the user and suggest the smallest change that restores consistency.
