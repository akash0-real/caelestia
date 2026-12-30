#!/usr/bin/env bash
set -euo pipefail

SHADER_DIR="$HOME/.config/caelestia/shaders"

get_opt_val() {
    hyprctl getoption "$1" 2>/dev/null | head -n 1 | awk '{print $2}'
}

get_active_ws_id() {
    hyprctl activeworkspace -j 2>/dev/null | python3 -c 'import sys,json; print(json.load(sys.stdin).get("id", 1))' 2>/dev/null || echo "1"
}

get_active_ws_layout() {
    hyprctl activeworkspace -j 2>/dev/null | python3 -c 'import sys,json; print(json.load(sys.stdin).get("tiledLayout", "dwindle"))' 2>/dev/null || echo "dwindle"
}

case "${1:-status}" in
    status)
        layout="$(get_active_ws_layout)"
        [ -z "$layout" ] && layout="dwindle"

        shader_raw="$(get_opt_val decoration:screen_shader)"
        shader_key="off"
        case "$shader_raw" in
            *vibrance.glsl*) shader_key="vibrance" ;;
            *warm.glsl*) shader_key="warm" ;;
            *monochrome.glsl*) shader_key="monochrome" ;;
            *crt.glsl*) shader_key="crt" ;;
        esac

        border_sz="$(get_opt_val general:border_size)"
        zen="0"
        [ "$border_sz" = "0" ] && zen="1"

        scroll_dir="$(get_opt_val scrolling:direction)"
        [ -z "$scroll_dir" ] && scroll_dir="down"

        echo "$layout $shader_key $zen $scroll_dir"
        ;;
    layout)
        target="${2:-dwindle}"
        ws_id="$(get_active_ws_id)"
        if [ "$target" = "scrolling" ]; then
            hyprctl eval "hl.workspace_rule({ workspace = \"$ws_id\", layout = \"scrolling\", layout_opts = { direction = \"down\" } })" >/dev/null 2>&1 || true
            caelestia shell ipc call toaster info "Workspace $ws_id" "Vertical Scrolling (Niri)" "view_carousel" >/dev/null 2>&1 || true
        else
            hyprctl eval "hl.workspace_rule({ workspace = \"$ws_id\", layout = \"dwindle\" })" >/dev/null 2>&1 || true
            caelestia shell ipc call toaster info "Workspace $ws_id" "Dwindle (Tiling)" "view_carousel" >/dev/null 2>&1 || true
        fi
        ;;
    shader)
        key="${2:-off}"
        path=""
        label="Off"
        case "$key" in
            vibrance)   path="$SHADER_DIR/vibrance.glsl"; label="Vibrance Boost" ;;
            warm)       path="$SHADER_DIR/warm.glsl"; label="Warm Night" ;;
            monochrome) path="$SHADER_DIR/monochrome.glsl"; label="Monochrome Focus" ;;
            crt)        path="$SHADER_DIR/crt.glsl"; label="Retro CRT" ;;
        esac
        hyprctl eval "hl.config({ decoration = { screen_shader = \"$path\" } })" >/dev/null 2>&1 || true
        caelestia shell ipc call toaster info "Screen Shader" "$label" "auto_fix_high" >/dev/null 2>&1 || true
        ;;
    zen)
        en="${2:-0}"
        if [ "$en" = "1" ]; then
            hyprctl eval 'hl.config({ general = { gaps_in = 0, gaps_out = 0, border_size = 0 }, decoration = { rounding = 0, dim_inactive = false, blur = { enabled = false } } })' >/dev/null 2>&1 || true
            if [ "$(caelestia shell ipc call drawers isOpen bar 2>/dev/null || echo 0)" = "1" ]; then
                caelestia shell ipc call drawers toggle bar >/dev/null 2>&1 || true
            fi
            caelestia shell ipc call toaster info "Cinema Mode" "Full-bleed focus enabled" "movie" >/dev/null 2>&1 || true
        else
            hyprctl eval 'hl.config({ general = { gaps_in = 5, gaps_out = 10, border_size = 3 }, decoration = { rounding = 15, dim_inactive = true, blur = { enabled = true } } })' >/dev/null 2>&1 || true
            caelestia shell ipc call toaster info "Cinema Mode" "Restored normal layout" "desktop_windows" >/dev/null 2>&1 || true
        fi
        ;;
    scroll-dir)
        dir="${2:-down}"
        ws_id="$(get_active_ws_id)"
        if [ "$dir" = "down" ]; then
            hyprctl eval "hl.config({ scrolling = { direction = \"down\" } }); hl.workspace_rule({ workspace = \"$ws_id\", layout = \"scrolling\", layout_opts = { direction = \"down\" } })" >/dev/null 2>&1 || true
            caelestia shell ipc call toaster info "Workspace $ws_id" "Vertical Scrolling (Down)" "swap_vert" >/dev/null 2>&1 || true
        else
            hyprctl eval "hl.config({ scrolling = { direction = \"right\" } }); hl.workspace_rule({ workspace = \"$ws_id\", layout = \"scrolling\", layout_opts = { direction = \"right\" } })" >/dev/null 2>&1 || true
            caelestia shell ipc call toaster info "Workspace $ws_id" "Horizontal Scrolling (Right)" "swap_horiz" >/dev/null 2>&1 || true
        fi
        ;;
    *)
        echo "Usage: $0 [status|layout <dwindle|scrolling>|scroll-dir <down|right>|shader <off|vibrance|warm|monochrome|crt>|zen <0|1>]" >&2
        exit 1
        ;;
esac
