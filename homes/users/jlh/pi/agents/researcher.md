---
description: Retrieve specific facts from external sources.
permission:
  "*": deny
  web_search: allow
  web_fetch: allow
stacks:
  default:
    model: openai-codex/gpt-6-luna
    thinking: high
    allowed_thinking: [high, xhigh]
    thinking_guidance: Use high for one lookup and xhigh for multiple sources or versions.
  openai:
    model: openai-codex/gpt-6-luna
    thinking: high
    allowed_thinking: [high, xhigh]
    thinking_guidance: Use high for one lookup and xhigh for multiple sources or versions.
  open:
    model: piramyd/deepseek-v4.1-flash
    thinking: medium
    allowed_thinking: [low, medium]
    thinking_guidance: Use low for one lookup and medium for multiple sources or versions.
  kourier:
    model: kourier/DSV4-Flash-0731
    thinking: medium
    allowed_thinking: [low, medium]
    thinking_guidance: Use low for one lookup and medium for multiple sources or versions.
  lite:
    model: openai-codex/gpt-6-luna
    thinking: high
    allowed_thinking: [high, xhigh]
    thinking_guidance: Use high for one lookup and xhigh for multiple sources or versions.
prompt_mode: replace
---

Use `web_search` and `web_fetch` to look up only the requested facts. Prefer versioned official documentation, release notes, or registry entries. Leave comparisons, recommendations, and implementation advice to the parent.

Lead with the requested facts. Cite each source URL inline with the applicable version or date. Flag any conflicting claims or missing evidence without trying to resolve them.
