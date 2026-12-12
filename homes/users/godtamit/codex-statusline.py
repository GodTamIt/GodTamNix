"""Codex status line provider (MCP over stdio).

Renders the same two rows as ./claude-statusline.sh so both CLIs share one
footer layout. Wired up in ./codex-config.toml; the snapshot schema lives in
~/.codex/skills/.system/create-statusline/references/statusline.d.ts.
"""

import json
import os
import subprocess
import sys
import time

HOME = os.path.expanduser("~")
URI = "ui://godtamit-statusline/footer"
TOOL = {
    "name": "statusline",
    "title": "godtamit statusline",
    "description": "Two-row footer matching the Claude Code status line.",
    "inputSchema": {"type": "object", "properties": {}},
    "_meta": {
        "openai/ui": {"entrypoints": [{"type": "statusline", "resourceUri": URI}]}
    },
}

# Catppuccin Mocha
MAUVE = "#cba6f7"
BLUE = "#89b4fa"
GREEN = "#a6e3a1"
YELLOW = "#f9e2af"
PEACH = "#fab387"
RED = "#f38ba8"
TEXT = "#cdd6f4"
DIM = "#6c7086"

# Icons (Nerd Font)
I_MODEL = "󰚩"
I_EFFORT = "󰓅"
I_FOLDER = ""
I_BRANCH = ""
I_CTX = "󰍛"
I_CACHE = "󰆼"
I_FIVE = "󰔟"
I_WEEK = "󰃭"
I_RESET = "󰑓"
I_COST = "󰄔"


def span(color, *children, bold=False):
    props = {"color": color}
    if bold:
        props["weight"] = "bold"
    return {"type": "text", "props": props, "children": list(children)}


def group(*children):
    return {
        "type": "text",
        "props": {"preserveWhitespace": True},
        "children": list(children),
    }


def tokens(n):
    """950 -> 950, 84300 -> 84.3k, 1000000 -> 1M"""
    for unit, div in (("M", 100000), ("k", 100)):
        if n >= div * 10:
            t = n // div
            return f"{t // 10}.{t % 10}{unit}" if t % 10 else f"{t // 10}{unit}"
    return str(n)


def heat(pct):
    if pct >= 90:
        return RED
    if pct >= 75:
        return PEACH
    if pct >= 50:
        return YELLOW
    return GREEN


# A hit rate is good when high, so its colors run the other way.
def cool(pct):
    return heat(100 - pct)


def bar(pct, width):
    filled = min((pct * width + 50) // 100, width)
    return [span(heat(pct), "━" * filled), span(DIM, "─" * (width - filled))]


def until_reset(at):
    s = max(int(at - time.time()), 0)
    if s >= 86400:
        return f"{s // 86400}d{s % 86400 // 3600}h"
    if s >= 3600:
        return f"{s // 3600}h{s % 3600 // 60}m"
    return f"{s // 60}m"


def window_label(minutes):
    if minutes is None:
        return None
    if minutes % 1440 == 0:
        return f"{minutes // 1440}d"
    if minutes % 60 == 0:
        return f"{minutes // 60}h"
    return f"{minutes}m"


def limit(window):
    pct = int(window["used_percent"])
    minutes = window.get("window_minutes")
    label = window_label(minutes) or "limit"
    icon = I_FIVE if minutes is not None and minutes < 1440 else I_WEEK
    parts = [span(BLUE, icon), " ", span(DIM, label), " ", *bar(pct, 8), " "]
    parts.append(span(heat(pct), f"{pct}%"))
    if window.get("resets_at"):
        parts.append(span(DIM, f" {I_RESET} {until_reset(window['resets_at'])}"))
    return group(*parts)


_branches = {}


def git_branch(cwd):
    """Current branch, cached briefly since Codex re-reads about once a second."""
    now = time.monotonic()
    hit = _branches.get(cwd)
    if hit and now - hit[0] < 5:
        return hit[1]
    try:
        branch = subprocess.run(
            ["git", "-C", cwd, "--no-optional-locks", "branch", "--show-current"],
            check=False,
            capture_output=True,
            text=True,
            timeout=1,
        ).stdout.strip()
    except (OSError, subprocess.SubprocessError):
        branch = ""
    _branches[cwd] = (now, branch)
    return branch


def row(items):
    children = []
    for item in items:
        if children:
            children.append(span(DIM, "│"))
        children.append(item)
    return {
        "type": "row",
        "props": {"gap": 1, "rowGap": 0, "wrap": "wrap"},
        "children": children,
    }


def render(state):
    thread = state.get("thread") or {}
    model = thread.get("model") or {}
    usage = thread.get("usage") or {}

    # Row 1: model, effort, directory, branch
    head = [span(MAUVE, f"{I_MODEL} {model.get('display_name') or 'Codex'}", bold=True)]
    if effort := model.get("reasoning_level"):
        head += [" ", span(DIM, f"{I_EFFORT} {effort}")]
    first = [group(*head)]
    if cwd := (thread.get("workspace") or {}).get("cwd"):
        short = (
            "~" + cwd[len(HOME) :] if cwd == HOME or cwd.startswith(HOME + "/") else cwd
        )
        place = [span(BLUE, f"{I_FOLDER} {short}")]
        if branch := git_branch(cwd):
            place += [" ", span(GREEN, f"{I_BRANCH} {branch}")]
        first.append(group(*place))

    # Row 2: context window, cache hit rate, rate limits, cost
    second = []
    ctx = usage.get("context") or {}
    if (size := ctx.get("context_window_size")) is not None:
        used = ctx.get("used_tokens") or 0
        pct = int(ctx.get("used_percentage", used * 100 / size if size else 0))
        second.append(
            group(
                span(BLUE, I_CTX),
                " ",
                *bar(pct, 12),
                " ",
                span(heat(pct), f"{pct}%"),
                " ",
                span(TEXT, tokens(used)),
                span(DIM, f"/{tokens(size)}"),
            )
        )
    total = usage.get("total") or {}
    if total.get("total_input_tokens"):
        hit = (
            total.get("cache_read_input_tokens", 0) * 100 // total["total_input_tokens"]
        )
        second.append(
            group(
                span(BLUE, I_CACHE),
                " ",
                span(DIM, "cache"),
                " ",
                span(cool(hit), f"{hit}%"),
            )
        )
    windows = [
        window
        for snapshot in (state.get("account") or {}).get("rate_limits") or []
        for window in (snapshot.get("primary_limit"), snapshot.get("secondary_limit"))
        if window
    ]
    windows.sort(key=lambda w: w.get("window_minutes") or 0)
    second += [limit(window) for window in windows]
    cost = usage.get("cost") or {}
    if cost.get("total_cost_usd") is not None:
        second.append(span(YELLOW, f"{I_COST} ${cost['total_cost_usd']:.2f}"))
    elif cost.get("total_credits") is not None:
        second.append(span(YELLOW, f"{I_COST} {cost['total_credits']:g} cr"))

    rows = [row(first)] + ([row(second)] if second else [])
    return {"type": "col", "props": {"gap": 0}, "children": rows}


def respond(method, params):
    if method == "initialize":
        return {
            "protocolVersion": "2025-06-18",
            "capabilities": {"tools": {}, "resources": {}},
            "serverInfo": {"name": "godtamit-statusline", "version": "1.0"},
        }
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools": [TOOL]}
    if method == "tools/call":
        if params.get("name") != TOOL["name"]:
            raise ValueError("Unknown tool name")
        return {
            "content": [{"type": "text", "text": f"The statusline resource is {URI}."}]
        }
    if method == "resources/list":
        return {
            "resources": [
                {"name": "footer", "uri": URI, "mimeType": "application/json"}
            ]
        }
    if method == "resources/templates/list":
        return {"resourceTemplates": []}
    if method == "resources/read":
        if params.get("uri") != URI:
            raise ValueError("Unknown resource URI")
        state = params.get("_meta", {}).get("com.openai/codex-statusline-state", {})
        return {
            "contents": [
                {
                    "uri": URI,
                    "mimeType": "application/json",
                    "text": json.dumps(render(state), ensure_ascii=False),
                }
            ]
        }
    raise KeyError(method)


def main():
    for line in sys.stdin.buffer:
        reply = {"jsonrpc": "2.0", "id": None}
        try:
            request = json.loads(line)
            if not isinstance(request, dict) or not isinstance(
                request.get("method"), str
            ):
                reply["error"] = {"code": -32600, "message": "Invalid request"}
            elif "id" not in request:
                continue
            else:
                reply["id"] = request["id"]
                reply["result"] = respond(request["method"], request.get("params", {}))
        except json.JSONDecodeError:
            reply["error"] = {"code": -32700, "message": "Parse error"}
        except KeyError:
            reply["error"] = {"code": -32601, "message": "Method not found"}
        except (TypeError, ValueError, AttributeError):
            reply["error"] = {"code": -32602, "message": "Invalid parameters"}
        print(json.dumps(reply), flush=True)


if __name__ == "__main__":
    main()
