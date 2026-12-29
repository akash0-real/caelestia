#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia"
STATE_FILE="$STATE_DIR/night-light.env"
mkdir -p "$STATE_DIR"

ENABLED=0
STRENGTH=45
if [ -f "$STATE_FILE" ]; then
    # shellcheck disable=SC1090
    source "$STATE_FILE"
fi

calc_temp() {
    local s="$1"
    (( s < 0 )) && s=0
    (( s > 100 )) && s=100
    echo $(( 6500 - s * 45 ))
}

ensure_daemon() {
    if ! pgrep -x hyprsunset >/dev/null 2>&1; then
        nohup hyprsunset >/dev/null 2>&1 </dev/null &
        disown || true
        for _ in 1 2 3 4 5 6 7 8; do
            sleep 0.1
            hyprctl hyprsunset temperature >/dev/null 2>&1 && break || true
        done
    fi
}

apply_state() {
    local en="$1"
    local st="$2"
    local temp
    temp="$(calc_temp "$st")"
    if [ "$en" = "1" ]; then
        ensure_daemon
        hyprctl hyprsunset temperature "$temp" >/dev/null 2>&1 || true
    else
        if pgrep -x hyprsunset >/dev/null 2>&1; then
            hyprctl hyprsunset identity >/dev/null 2>&1 || true
        fi
    fi
}

case "${1:-status}" in
    status)
        echo "$ENABLED $STRENGTH $(calc_temp "$STRENGTH")"
        ;;
    set)
        ENABLED="${2:-0}"
        STRENGTH="${3:-$STRENGTH}"
        (( STRENGTH < 0 )) && STRENGTH=0
        (( STRENGTH > 100 )) && STRENGTH=100
        printf 'ENABLED=%s\nSTRENGTH=%s\n' "$ENABLED" "$STRENGTH" > "$STATE_FILE"
        apply_state "$ENABLED" "$STRENGTH"
        ;;
    toggle)
        if [ "$ENABLED" = "1" ]; then ENABLED=0; else ENABLED=1; fi
        printf 'ENABLED=%s\nSTRENGTH=%s\n' "$ENABLED" "$STRENGTH" > "$STATE_FILE"
        apply_state "$ENABLED" "$STRENGTH"
        ;;
    apply)
        apply_state "$ENABLED" "$STRENGTH"
        ;;
    *)
        echo "Usage: $0 [status|set <0|1> <0-100>|toggle|apply]" >&2
        exit 1
        ;;
esac
