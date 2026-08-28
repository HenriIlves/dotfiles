#!/usr/bin/env bash
# Keep a lone window on the big TV centered at ~half width and half height;
# full-screen tiling everywhere else (built-in display, any other external monitor).
#
# AeroSpace has no smart-gaps feature and gaps are per-monitor only, so the only
# lever is rewriting the four gaps.outer.* entries for the TV in aerospace.toml and
# reloading. smart-gaps-watch.sh drives this from `aerospace subscribe`.
#
# Usage: smart-gaps.sh auto|toggle|clear|reset|filter

set -uo pipefail

TV_PATTERN='LG TV SSCR2'  # substring of the monitor name, see `aerospace list-monitors`
                          # must match the monitor."..." entries in aerospace.toml
CENTER_FRACTION_H=0.53     # share of the TV width a lone window gets
CENTER_FRACTION_V=0.63     # share of the TV height a lone window gets

# The TV's gaps outside centered mode. These must match what the managed block in
# aerospace.toml is committed with, otherwise the git clean filter stops working.
NORMAL_LEFT=15
NORMAL_RIGHT=15
NORMAL_TOP=15
NORMAL_BOTTOM=15

FALLBACK_WIDTH=3840       # used when the display size can't be read
FALLBACK_HEIGHT=2160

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

# Logical (point) size of a monitor as "WIDTH HEIGHT", cached — system_profiler
# takes a second or two.
logical_size() {
    local monitor="$1" cache_file size
    cache_file="${CACHE}/dims-$(printf '%s' "$monitor" | tr -c '[:alnum:]' '_')"
    if [ -s "$cache_file" ]; then
        cat "$cache_file"
        return
    fi
    size=$(system_profiler SPDisplaysDataType -json 2>/dev/null |
        python3 -c '
import json, sys
want = sys.argv[1].lower()
screens = []
for gpu in json.load(sys.stdin).get("SPDisplaysDataType", []):
    screens += gpu.get("spdisplays_ndrvs", [])
def size(s):
    # "_spdisplays_resolution" is the logical size, e.g. "1512 x 982 @ 120.00Hz"
    w, _, rest = s.get("_spdisplays_resolution", "").partition("x")
    return "%d %d" % (int(w.strip()), int(rest.split("@")[0].strip()))
for pick in (lambda s: want in s.get("_name", "").lower(),
             lambda s: s.get("spdisplays_main") == "spdisplays_yes"):
    for s in screens:
        if pick(s):
            print(size(s))
            sys.exit(0)
sys.exit(1)
' "$monitor" 2>/dev/null)
    case $size in
        [0-9]*\ [0-9]*) ;;
        *) size="$FALLBACK_WIDTH $FALLBACK_HEIGHT" ;;
    esac
    printf '%s' "$size" | tee "$cache_file"
}

# Padding needed on each side so the window keeps $2 of the $1 points available.
edge_gap() { awk -v v="$1" -v f="$2" 'BEGIN { printf "%d", int(v * (1 - f) / 2 + 0.5) }'; }

set_gap() { # $1 = left|right|top|bottom, $2 = value
    # No backreference in the replacement: "\1${gap}" would be ambiguous once the
    # value starts with a digit, so spell the whole match out instead.
    sed -i '' -E "/^outer\.$1 /s/monitor\.\"${TV_PATTERN}\" = [0-9]+/monitor.\"${TV_PATTERN}\" = $2/" "$CONFIG" ||
        die "failed to rewrite $CONFIG"
    # sed happily matches nothing, so confirm the line really carries the new value —
    # otherwise a mismatched monitor name would fail silently while the state flipped.
    grep -qE "^outer\.$1 .*monitor\.\"${TV_PATTERN}\" = $2[ ,}]" "$CONFIG" ||
        die "no gaps entry for monitor \"${TV_PATTERN}\" on outer.$1 in $CONFIG (check the name with \`aerospace list-monitors\`)"
}

apply() { # $1 = center|full, $2 = monitor name (only needed for center)
    local left right top bottom size
    if [ "$1" = center ]; then
        size=$(logical_size "$2")
        left=$(edge_gap "${size% *}" "$CENTER_FRACTION_H"); right=$left
        top=$(edge_gap "${size#* }" "$CENTER_FRACTION_V"); bottom=$top
    else
        left=$NORMAL_LEFT; right=$NORMAL_RIGHT; top=$NORMAL_TOP; bottom=$NORMAL_BOTTOM
    fi
    grep -q '>>> smart-gaps managed >>>' "$CONFIG" || die "managed block missing from $CONFIG"
    set_gap left "$left"
    set_gap right "$right"
    set_gap top "$top"
    set_gap bottom "$bottom"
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
        # normal values so a centered TV never shows up as a diff. No lock, no state,
        # no side effects. Wired up in .gitattributes at the repo root.
        sed -E \
            -e "/^outer\.left /s/monitor\.\"${TV_PATTERN}\" = [0-9]+/monitor.\"${TV_PATTERN}\" = ${NORMAL_LEFT}/" \
            -e "/^outer\.right /s/monitor\.\"${TV_PATTERN}\" = [0-9]+/monitor.\"${TV_PATTERN}\" = ${NORMAL_RIGHT}/" \
            -e "/^outer\.top /s/monitor\.\"${TV_PATTERN}\" = [0-9]+/monitor.\"${TV_PATTERN}\" = ${NORMAL_TOP}/" \
            -e "/^outer\.bottom /s/monitor\.\"${TV_PATTERN}\" = [0-9]+/monitor.\"${TV_PATTERN}\" = ${NORMAL_BOTTOM}/"
        ;;
    *)
        die "unknown command '$1' (expected auto|toggle|clear|reset|filter)"
        ;;
esac
