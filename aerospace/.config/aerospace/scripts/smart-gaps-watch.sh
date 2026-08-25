#!/usr/bin/env bash
# Re-evaluate smart-gaps.sh whenever AeroSpace's focus or workspace changes.
# Started from after-startup-command in aerospace.toml.
#
# There is no window-closed event in AeroSpace 0.21, but closing a window moves
# focus, so focus-changed covers the "second window went away" case. Window
# opens are handled by the catch-all on-window-detected rule in aerospace.toml.

set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SMART="${DIR}/smart-gaps.sh"
PIDFILE="${HOME}/.cache/aerospace/smart-gaps-watch.pid"

mkdir -p "$(dirname "$PIDFILE")"

# AeroSpace re-runs after-startup-command on every restart; keep exactly one watcher.
if [ -s "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    exit 0
fi
printf '%s' "$$" > "$PIDFILE"
trap 'rm -f "$PIDFILE"' EXIT INT TERM

"$SMART" auto || true

aerospace subscribe --all --no-send-initial 2>/dev/null | while IFS= read -r line; do
    case $line in
        *focused-workspace-changed*|*focused-monitor-changed*)
            # Moving somewhere else drops any manual override, so it never
            # silently follows you around.
            "$SMART" clear || true
            ;;
        *mode-changed*)
            : ;;
        *)
            "$SMART" auto || true
            ;;
    esac
done
