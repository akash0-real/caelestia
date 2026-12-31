#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="${1:-backup}"

FILES=(
  ".config/caelestia/hypr-user.lua"
  ".config/caelestia/hypr-vars.lua"
  ".config/caelestia/shell.json"
  ".config/caelestia/user-config.fish"
  ".config/caelestia/logo.svg"
  ".config/caelestia/night-light.sh"
  ".config/caelestia/hypr-features.sh"
  ".config/caelestia/keybinds-menu.sh"
  ".config/caelestia/fast-screenshot.sh"
  ".config/swappy/config"
  ".config/caelestia/shaders/vibrance.glsl"
  ".config/caelestia/shaders/warm.glsl"
  ".config/caelestia/shaders/monochrome.glsl"
  ".config/caelestia/shaders/crt.glsl"
  ".config/quickshell/caelestia/modules/nexus/pages/WallpaperAndStyle.qml"
  ".config/quickshell/caelestia/modules/overlays/CaptureSurface.qml"
  ".config/nvim/init.lua"
  ".config/nvim/lua/config/autocmds.lua"
  ".config/zed/settings.json"
  ".gitconfig"
)

case "$MODE" in
  backup)
    for rel in "${FILES[@]}"; do
      src="$HOME/$rel"
      dst="$DIR/$rel"
      if [ -f "$src" ]; then
        mkdir -p "$(dirname "$dst")"
        cp "$src" "$dst"
      fi
    done
    echo "Backed up user overrides into $DIR"
    ;;
  restore)
    for rel in "${FILES[@]}"; do
      src="$DIR/$rel"
      dst="$HOME/$rel"
      if [ -f "$src" ]; then
        mkdir -p "$(dirname "$dst")"
        cp "$src" "$dst"
      fi
    done
    echo "Restored user overrides from $DIR to $HOME"
    ;;
  *)
    echo "Usage: $0 [backup|restore]" >&2
    exit 1
    ;;
esac
