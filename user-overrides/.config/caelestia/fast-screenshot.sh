#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-region}"
SAVE_DIR="$HOME/Pictures/Screenshots"

copy_and_save() {
    local img="$1"
    # Copy to clipboard FIRST (instant)
    wl-copy -t image/png < "$img"
    # Toast + save to ~/Pictures/Screenshots asynchronously so clipboard is never blocked
    (
        caelestia shell ipc call toaster info "Screenshot" "Copied to clipboard" "content_copy" >/dev/null 2>&1 || true
        mkdir -p "$SAVE_DIR"
        mv "$img" "$SAVE_DIR/screenshot-$(date +%Y%m%d-%H%M%S).png"
    ) &
}

case "$MODE" in
    geom)
        geom="${2:-}"
        [ -z "$geom" ] && exit 1
        sleep 0.04
        grim -l 0 -g "$geom" - | wl-copy -t image/png
        caelestia shell ipc call toaster info "Screenshot" "Copied to clipboard" "content_copy" >/dev/null 2>&1 &
        ;;
    region)
        geom="$(slurp -b '#00000066' -c '#f5b6c1ff' -w 2 2>/dev/null)" || exit 0
        [ -z "$geom" ] && exit 0
        tmp="$(mktemp /tmp/shot-XXXXXX.png)"
        grim -l 0 -g "$geom" "$tmp"
        copy_and_save "$tmp"
        ;;
    screen)
        mon="$(hyprctl monitors -j 2>/dev/null | python3 -c 'import sys,json; ms=json.load(sys.stdin); print(next((m["name"] for m in ms if m.get("focused")), ms[0]["name"] if ms else ""))' 2>/dev/null || true)"
        tmp="$(mktemp /tmp/shot-XXXXXX.png)"
        if [ -n "$mon" ]; then
            grim -l 0 -o "$mon" "$tmp"
        else
            grim -l 0 "$tmp"
        fi
        copy_and_save "$tmp"
        ;;
    edit)
        geom="$(slurp -b '#00000066' -c '#f5b6c1ff' -w 2 2>/dev/null)" || exit 0
        [ -z "$geom" ] && exit 0
        grim -l 0 -g "$geom" - | swappy -f -
        ;;
    *)
        echo "Usage: $0 [region|screen|edit]" >&2
        exit 1
        ;;
esac
