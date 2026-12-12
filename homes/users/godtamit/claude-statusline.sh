# Claude Code status line: reads the session JSON on stdin, prints two rows.
# Packaged with writeShellApplication (see ./default.nix), which adds the
# shebang and `set -euo pipefail`.

# Catppuccin Mocha
fg() { printf '\033[38;2;%d;%d;%dm' "$@"; }
mauve=$(fg 203 166 247)
blue=$(fg 137 180 250)
green=$(fg 166 227 161)
yellow=$(fg 249 226 175)
peach=$(fg 250 179 135)
red=$(fg 243 139 168)
text=$(fg 205 214 244)
dim=$(fg 108 112 134)
bold=$'\033[1m'
reset=$'\033[0m'
sep=" ${dim}│${reset} "

# Icons (Nerd Font)
i_model='󰚩'
i_effort='󰓅'
i_folder=''
i_branch=''
i_ctx='󰍛'
i_cache='󰆼'
i_five='󰔟'
i_week='󰃭'
i_reset='󰑓'
i_cost='󰄔'

# Unit-separator delimited, so that empty fields survive `read`.
IFS=$'\x1f' read -r model effort dir used size pct cache cost five five_at week week_at < <(
    jq -r '
    def num: if . == null then "" else (floor | tostring) end;
    (.context_window // {}) as $c
    | ($c.current_usage // {}) as $u
    | (($u.input_tokens // 0)
        + ($u.cache_creation_input_tokens // 0)
        + ($u.cache_read_input_tokens // 0)) as $used
    | ($c.context_window_size // 200000) as $size
    | [
        .model.display_name // "Claude",
        .effort.level // "",
        .workspace.current_dir // .cwd // "",
        ($used | num),
        ($size | num),
        ($c.used_percentage // ($used * 100 / $size) | num),
        (.prompt_cache.hit_ratio | if . == null then null else . * 100 end | num),
        (.cost.total_cost_usd // 0 | tostring),
        (.rate_limits.five_hour.used_percentage | num),
        (.rate_limits.five_hour.resets_at | num),
        (.rate_limits.seven_day.used_percentage | num),
        (.rate_limits.seven_day.resets_at | num)
      ]
    | join("\u001f")
  '
)

# 950 -> 950, 84300 -> 84.3k, 1000000 -> 1M
tokens() {
    local n=$1 unit div t
    if ((n >= 1000000)); then
        unit=M div=100000
    elif ((n >= 1000)); then
        unit=k div=100
    else
        printf '%d' "$n"
        return
    fi
    t=$((n / div))
    if ((t % 10)); then
        printf '%d.%d%s' $((t / 10)) $((t % 10)) "$unit"
    else
        printf '%d%s' $((t / 10)) "$unit"
    fi
}

heat() {
    if (($1 >= 90)); then
        printf '%s' "$red"
    elif (($1 >= 75)); then
        printf '%s' "$peach"
    elif (($1 >= 50)); then
        printf '%s' "$yellow"
    else
        printf '%s' "$green"
    fi
}

# A hit rate is good when high, so its colors run the other way.
cool() {
    heat $((100 - $1))
}

# bar <percent> <width>
bar() {
    local filled=$((($1 * $2 + 50) / 100)) i
    ((filled > $2)) && filled=$2
    heat "$1"
    for ((i = 0; i < filled; i++)); do printf '━'; done
    printf '%s' "$dim"
    for ((i = filled; i < $2; i++)); do printf '─'; done
    printf '%s' "$reset"
}

# Time remaining until a Unix timestamp: 3d4h, 2h10m, 7m
until_reset() {
    local s=$(($1 - $(date +%s)))
    ((s < 0)) && s=0
    if ((s >= 86400)); then
        printf '%dd%dh' $((s / 86400)) $((s % 86400 / 3600))
    elif ((s >= 3600)); then
        printf '%dh%dm' $((s / 3600)) $((s % 3600 / 60))
    else
        printf '%dm' $((s / 60))
    fi
}

# limit <icon> <label> <percent> <resets_at>
limit() {
    printf '%s%s %s%s %s %s%d%%%s' "$blue" "$1" "$dim" "$2" "$(bar "$3" 8)" "$(heat "$3")" "$3" "$reset"
    [[ -n $4 ]] && printf ' %s%s %s%s' "$dim" "$i_reset" "$(until_reset "$4")" "$reset"
    return 0
}

# Row 1: model, effort, directory, branch
row="${bold}${mauve}${i_model} ${model}${reset}"
[[ -n $effort ]] && row+=" ${dim}${i_effort} ${effort}${reset}"
if [[ -n $dir ]]; then
    short=$dir
    [[ $dir == "$HOME" || $dir == "$HOME"/* ]] && short="~${dir#"$HOME"}"
    row+="${sep}${blue}${i_folder} ${short}${reset}"
    branch=$(git -C "$dir" --no-optional-locks branch --show-current 2>/dev/null || true)
    [[ -n $branch ]] && row+=" ${green}${i_branch} ${branch}${reset}"
fi
printf '%s\n' "$row"

# Row 2: context window, prompt cache hit rate, rate limits (subscribers only), API cost
row="${blue}${i_ctx}${reset} $(bar "$pct" 12) $(heat "$pct")${pct}%${reset}"
row+=" ${text}$(tokens "$used")${dim}/$(tokens "$size")${reset}"
[[ -n $cache ]] && row+="${sep}${blue}${i_cache} ${dim}cache $(cool "$cache")${cache}%${reset}"
[[ -n $five ]] && row+="${sep}$(limit "$i_five" 5h "$five" "$five_at")"
[[ -n $week ]] && row+="${sep}$(limit "$i_week" 7d "$week" "$week_at")"
row+="${sep}${yellow}${i_cost} $(LC_ALL=C printf '$%.2f' "$cost")${reset}"
printf '%s\n' "$row"
