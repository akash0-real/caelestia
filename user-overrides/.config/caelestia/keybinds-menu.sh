#!/usr/bin/env bash
set -euo pipefail

# Toggle off if already open
if pgrep -x fuzzel >/dev/null 2>&1; then
    pkill -x fuzzel
    exit 0
fi

ENTRIES=$(cat <<'EOF'
󰌌  Super + Space             │  Keybinds Cheatsheet (this menu)
󰍜  Super + Alt + S           │  Toggle Left Sidebar (Bar)
󰕮  Super + Alt + L           │  Switch Layout: Dwindle ↔ Scrolling
󰡍  Super + P                 │  Scrolling: Promote to Dedicated Full Tab │ Dwindle: Pin
󰩨  Super + Alt + . / ,       │  Scrolling: Cycle Row Size (35/50/65/100%)
󰌌  Super + [ / ]             │  Switch Vertical Tabs Up / Down (or Super + 3-Finger Swipe)
󰿎  Super + Alt + Z           │  Toggle Zen / Cinema Mode (Full-bleed)
󰃟  Super + Alt + G           │  Cycle GPU Screen Shader (Vibrance/Warm/Mono/CRT)
󰍉  Super + Alt + = / - / 0   │  Smooth 144Hz Cursor Zoom In / Out / Reset
󰉋  Super + Alt + E           │  Floating Glass Yazi File Manager
󰀻  Super + A                 │  Launch Antigravity
󰖯  Super + Alt + \           │  Turn Active Window into Floating PiP
󰐃  Super + P                 │  Pin / Unpin Floating Window
󰖲  Super + Alt + Space       │  Toggle Floating (55%×60% Centered)
󰊓  Super + F / Alt + F       │  Fullscreen / Maximized
󰅖  Super + Q                 │  Close Active Window
󰍽  Super + R-Click / Alt+L   │  Drag Window (2-Finger or 1-Finger Touchpad) │ L-Click: Resize
󰆏  Super + V                 │  Clipboard History Picker
󰄀  Super + Shift + S         │  Screenshot Region (Freeze)
lock  Super + L              │  Lock Screen (Ctrl+Super+Alt+L to Restore)
󰑓  Ctrl + Super + Alt + R    │  Restart Caelestia Shell
  Foot: Ctrl + Shift + Z/X  │  Jump to Previous / Next Shell Prompt
󰌹  Foot: Ctrl + Shift + O    │  Open On-Screen URLs with Keyboard
󰈞  Fish: Ctrl + R / Ctrl + T │  Fuzzy Command History / Fuzzy File Finder
󰉋  Fish: y                   │  Yazi File Manager (cd on exit)
EOF
)

fuzzel --dmenu --prompt="Keybinds ❯ " --width=66 --lines=18 <<< "$ENTRIES" >/dev/null || true
