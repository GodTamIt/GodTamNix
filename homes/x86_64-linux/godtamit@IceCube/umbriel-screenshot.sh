if [[ $# -ne 2 || ($2 != clipboard && $2 != save) ]]; then
    printf 'Usage: umbriel-screenshot <output|window|region> <clipboard|save>\n' >&2
    exit 2
fi

case "$1" in
output)
    if ! output=$(umbriel outputs --json | jq -er 'first(.[] | select(.focused) | .name)') || [[ -z $output ]]; then
        printf 'umbriel-screenshot: could not find a focused output\n' >&2
        exit 1
    fi
    capture=(-o "$output")
    ;;
window)
    if ! window=$(umbriel focused-window --json | jq -er '.id | strings | select(length > 0)'); then
        printf 'umbriel-screenshot: could not find a focused window\n' >&2
        exit 1
    fi
    capture=(-T "$window")
    ;;
region)
    if ! region=$(slurp 2>/dev/null) || [[ -z $region ]]; then
        exit 0
    fi
    capture=(-g "$region")
    ;;
*)
    printf 'Usage: umbriel-screenshot <output|window|region> <clipboard|save>\n' >&2
    exit 2
    ;;
esac

if [[ $2 == save ]]; then
    dir="$HOME/Pictures/screenshots"
    mkdir -p "$dir"
    file="$dir/Screenshot_from_$(date '+%Y-%m-%d %H-%M-%S').png"
    temporary=$(mktemp "$dir/.screenshot.XXXXXX")
else
    temporary=$(mktemp)
fi
trap 'rm -f "$temporary"' EXIT

grim "${capture[@]}" - >"$temporary"
if [[ $2 == save ]]; then
    # Publish the finished PNG without replacing a screenshot from the same second.
    ln -T "$temporary" "$file"
fi
wl-copy --type image/png <"$temporary"
