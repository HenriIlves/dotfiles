#!/usr/bin/env bash
# Keep a lone window on the big TV centered at ~half width; full-width tiling
# everywhere else (built-in display, any other external monitor).
#
# AeroSpace has no smart-gaps feature and gaps are per-monitor only, so the only
# lever is rewriting gaps.outer.left/right for the TV in aerospace.toml and
# reloading. smart-gaps-watch.sh drives this from `aerospace subscribe`.
#
# Usage: smart-gaps.sh auto|toggle|clear|reset|filter

set -uo pipefail

TV_PATTERN='LG TV'      # substring of the monitor name, see `aerospace list-monitors`
CENTER_FRACTION=0.5     # share of the TV width a lone window gets
NORMAL_GAP=15           # matches the other gaps in aerospace.toml
FALLBACK_WIDTH=3840     # used when the display size can't be read

CONFIG="${HOME}/.config/aerospace/aerospace.toml"
CACHE="${HOME}/.cache/aerospace"
STATE="${CACHE}/smart-gaps.state"
OVERRIDE="${CACHE}/smart-gaps.override"
LOCK="${CACHE}/smart-gaps.lock"

mkdir -p "$CACHE"

die() { printf 'smart-gaps: %s\n' "$1" >&2; exit 1; }

# Serialize: the watcher and the on-window-detected callback can fire together.
acquire_lock() {
    # Drop a lock left behind by a killed run.
    if [ -d "$LOCK" ] && [ -z "$(find "$LOCK" -maxdepth 0 -mmin -1 2>/dev/null)" ]; then
        rmdir "$LOCK" 2>/dev/null
    fi
    local i=0
    while ! mkdir "$LOCK" 2>/dev/null; do
        i=$((i + 1))
        [ "$i" -gt 20 ] && exit 0   # someone else is already converging on the same state
        sleep 0.05
    done
    trap 'rmdir "$LOCK" 2>/dev/null' EXIT INT TERM
}

read_file() { [ -s "$1" ] && cat "$1"; }

# Logical (point) width of a monitor, cached — system_profiler takes a second or two.
logical_width() {
    local monitor="$1" cache_file width
    cache_file="${CACHE}/width-$(printf '%s' "$monitor" | tr -c '[:alnum:]' '_')"
    if [ -s "$cache_file" ]; then
        cat "$cache_file"
        return
    fi
    width=$(system_profiler SPDisplaysDataType -json 2>/dev/null |
        python3 -c '
import json, sys
want = sys.argv[1].lower()
screens = []
for gpu in json.load(sys.stdin).get("SPDisplaysDataType", []):
    screens += gpu.get("spdisplays_ndrvs", [])
def width(s):
    # "_spdisplays_resolution" is the logical size, e.g. "1512 x 982 @ 120.00Hz"
    return int(s.get("_spdisplays_resolution", "").split("x")[0].strip())
for pick in (lambda s: want in s.get("_name", "").lower(),
             lambda s: s.get("spdisplays_main") == "spdisplays_yes"):
    for s in screens:
        if pick(s):
            print(width(s))
            sys.exit(0)
sys.exit(1)
' "$monitor" 2>/dev/null)
    case $width in
        ''|*[!0-9]*) width=$FALLBACK_WIDTH ;;
    esac
    printf '%s' "$width" | tee "$cache_file"
}

side_gap() {
    local w
    w=$(logical_width "$1")
    awk -v w="$w" -v f="$CENTER_FRACTION" 'BEGIN { printf "%d", int(w * (1 - f) / 2 + 0.5) }'
}

apply() { # $1 = center|full, $2 = monitor name (only needed for center)
    local gap
    if [ "$1" = center ]; then gap=$(side_gap "$2"); else gap=$NORMAL_GAP; fi
    grep -q '>>> smart-gaps managed >>>' "$CONFIG" || die "managed block missing from $CONFIG"
    sed -i '' -E "/^outer\.(left|right) /s/(monitor\.\"${TV_PATTERN}\" = )[0-9]+/\1${gap}/" "$CONFIG" ||
        die "failed to rewrite $CONFIG"
    # sed happily matches nothing, so make sure both lines really carry the new value —
    # otherwise a mismatched monitor name would fail silently while the state flipped.
    if [ "$(grep -cE "^outer\.(left|right) .*monitor\.\"${TV_PATTERN}\" = ${gap}[ ,}]" "$CONFIG")" -ne 2 ]; then
        die "no gaps entry for monitor \"${TV_PATTERN}\" in $CONFIG (check the name with \`aerospace list-monitors\`)"
    fi
    printf '%s' "$1" > "$STATE"
    aerospace reload-config --no-gui
}

auto() {
    local monitor count want current override
    monitor=$(aerospace list-monitors --focused --format '%{monitor-name}' 2>/dev/null)
    count=$(aerospace list-windows --workspace focused --count 2>/dev/null)
    case $count in
        ''|*[!0-9]*) count=0 ;;
    esac

    override=$(read_file "$OVERRIDE")
    if [ -n "$override" ]; then
        want=$override
    elif [ "$count" -eq 1 ]; then
        want=center
    else
        want=full
    fi

    # Centering is a TV-only behaviour, override or not.
    case $monitor in
        *"$TV_PATTERN"*) ;;
        *) want=full ;;
    esac

    current=$(read_file "$STATE")
    [ -n "$current" ] || current=full
    [ "$want" = "$current" ] && return 0

    apply "$want" "$monitor"
}

case "${1:-auto}" in
    auto)
        acquire_lock
        auto
        ;;
    toggle)
        acquire_lock
        if [ "$(read_file "$STATE")" = center ]; then
            printf 'full' > "$OVERRIDE"
        else
            printf 'center' > "$OVERRIDE"
        fi
        auto
        ;;
    clear)
        acquire_lock
        rm -f "$OVERRIDE"
        auto
        ;;
    reset)
        acquire_lock
        rm -f "$OVERRIDE"
        apply full ''
        ;;
    filter)
        # git clean filter (stdin -> stdout): pin the managed gaps back to their
        # normal value so a centered TV never shows up as a diff. No lock, no state,
        # no side effects. Wired up in .gitattributes at the repo root.
        sed -E "/^outer\.(left|right) /s/monitor\.\"${TV_PATTERN}\" = [0-9]+/monitor.\"${TV_PATTERN}\" = ${NORMAL_GAP}/"
        ;;
    *)
        die "unknown command '$1' (expected auto|toggle|clear|reset|filter)"
        ;;
esac
