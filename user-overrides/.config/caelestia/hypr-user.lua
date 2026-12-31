-- User Hyprland configuration

hl.monitor({
    output   = "",
    mode     = "1920x1080@144",
    position = "auto",
    scale    = 1,
})

hl.config({
    misc = {
        vrr = 0,
        animate_manual_resizes = true,
        animate_mouse_windowdragging = true,
    },
    general = {
        border_size = 3,
        resize_on_border = true,
        extend_border_grab_area = 16,
        hover_icon_on_border = true,
        snap = {
            enabled = true,
            window_gap = 12,
            monitor_gap = 12,
            border_overlap = false,
        },
    },
    dwindle = {
        preserve_split = true,
        smart_resizing = true,
    },
    scrolling = {
        direction = "down",
    },
    input = {
        touchpad = {
            clickfinger_behavior = true,
            tap_and_drag = true,
        },
    },
    decoration = {
        dim_inactive = true,
        dim_strength = 0.08,
        blur = {
            size = 5,
            passes = 2,
            noise = 0.01,
            vibrancy = 0.16,
        },
    },
})

-- Snappy, cohesive resize, drag & workspace slide-fade curves (tuned for 144Hz)
hl.curve("smoothResize", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3, bezier = "smoothResize" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "smoothResize", style = "slidefade 15%" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 3, bezier = "smoothResize" })

-- Smart floating utility windows (clean centered cards instead of hijacking tiling)
hl.window_rule({
    match = { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol|nm-connection-editor|nwg-look)$" },
    float = true,
    center = true,
    size = "55% 60%",
})

-- Floating glass Yazi file manager
hl.window_rule({
    match = { class = "^yazi-float$" },
    float = true,
    center = true,
    size = "72% 72%",
})

-- App shortcuts & toggles
hl.bind("SUPER + A", hl.dsp.exec_cmd("app2unit -- antigravity"))
hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd("caelestia shell ipc call drawers toggle bar"))
hl.bind("SUPER + ALT + E", hl.dsp.exec_cmd("foot --app-id=yazi-float -e yazi"))
hl.bind("SUPER + Space", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/caelestia/keybinds-menu.sh"))

-- Instant (~70ms) Screenshot-to-Clipboard (grim -l 0 + wl-copy, async save)
hl.unbind("Print")
hl.unbind("SUPER + SHIFT + S")
hl.unbind("SUPER + SHIFT + ALT + S")
hl.bind("Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/caelestia/fast-screenshot.sh screen"), { locked = true })
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/caelestia/fast-screenshot.sh region"))
hl.bind("SUPER + SHIFT + ALT + S", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/caelestia/fast-screenshot.sh edit"))

-- Touchpad-friendly floating window drag (1-finger Super + Alt + Left-Click, plus fixed 2-finger Super + Right-Click)
hl.bind("SUPER + ALT + mouse:272", hl.dsp.window.drag(), { mouse = true })

-- Quick keyboard shortcuts for vertical Niri tabs (3-finger vertical swipe also works automatically in Scrolling workspaces)
hl.bind("SUPER + bracketleft", hl.dsp.focus({ direction = "up" }), { repeating = true })
hl.bind("SUPER + bracketright", hl.dsp.focus({ direction = "down" }), { repeating = true })

-- Scrolling layout controls (native Lua hl.dsp.layout for Hyprland 0.57)
-- Super + P: in Scrolling workspaces, promotes active window into its own row/column; in Dwindle, pins floating window
-- Super + Alt + . / ,: cycle row/column size (35% / 50% / 65% / 100%)
hl.bind("SUPER + ALT + Period", hl.dsp.layout("colresize +conf"))
hl.bind("SUPER + ALT + Comma", hl.dsp.layout("colresize -conf"))

-- Live Per-Workspace Layout Switcher: Dwindle <-> Vertical Scrolling (Niri-style)
-- Only affects the current workspace; other workspaces keep their own layout!
_G.caelestia_ws_scrolling = _G.caelestia_ws_scrolling or {}
local ws_scrolling = _G.caelestia_ws_scrolling

local promoted_full = {}
hl.unbind("SUPER + P")
hl.bind("SUPER + P", function()
    local ws = hl.get_active_workspace()
    if ws and ws_scrolling[tostring(ws.id)] then
        local win = hl.get_active_window()
        local addr = win and win.address or "default"
        if promoted_full[addr] then
            promoted_full[addr] = false
            hl.dispatch(hl.dsp.layout("colresize 0.5"))
        else
            promoted_full[addr] = true
            hl.dispatch(hl.dsp.layout("promote"))
            hl.dispatch(hl.dsp.layout("colresize 1.0"))
        end
    else
        hl.dispatch(hl.dsp.window.pin())
    end
end)
hl.bind("SUPER + ALT + L", function()
    local ws = hl.get_active_workspace()
    if not ws then return end
    local id = tostring(ws.id)
    local enable_scrolling = not ws_scrolling[id]
    ws_scrolling[id] = enable_scrolling
    if enable_scrolling then
        hl.workspace_rule({
            workspace = id,
            layout = "scrolling",
            layout_opts = { direction = "down" },
        })
        hl.exec_cmd("caelestia shell ipc call toaster info 'Workspace " .. id .. "' 'Vertical Scrolling (Niri)' 'view_carousel'")
    else
        hl.workspace_rule({
            workspace = id,
            layout = "dwindle",
        })
        hl.exec_cmd("caelestia shell ipc call toaster info 'Workspace " .. id .. "' 'Dwindle (Tiling)' 'view_carousel'")
    end
end)

-- Smooth 144Hz Live Cursor Zoom
-- Keyboard: Super + Alt + = / - (hold to zoom smoothly), Super + Alt + 0 (reset)
-- Mouse:    Super + Shift + Scroll Up / Down
local function zoom_in()
    local z = tonumber(hl.get_config("cursor.zoom_factor")) or 1.0
    hl.config({ cursor = { zoom_factor = math.min(5.0, z * 1.18) } })
end
local function zoom_out()
    local z = tonumber(hl.get_config("cursor.zoom_factor")) or 1.0
    local next_z = z / 1.18
    hl.config({ cursor = { zoom_factor = (next_z < 1.05) and 1.0 or next_z } })
end
hl.bind("SUPER + ALT + Equal", zoom_in, { repeating = true })
hl.bind("SUPER + ALT + Minus", zoom_out, { repeating = true })
hl.bind("SUPER + SHIFT + mouse_up", zoom_in)
hl.bind("SUPER + SHIFT + mouse_down", zoom_out)
hl.bind("SUPER + ALT + 0", function()
    hl.config({ cursor = { zoom_factor = 1.0 } })
end)

-- Live GLSL Screen Shader Cycler (Super + Alt + G)
local shader_dir = os.getenv("HOME") .. "/.config/caelestia/shaders/"
local shaders = {
    { name = "Off", path = "" },
    { name = "Vibrance Boost", path = shader_dir .. "vibrance.glsl" },
    { name = "Warm Night", path = shader_dir .. "warm.glsl" },
    { name = "Monochrome Focus", path = shader_dir .. "monochrome.glsl" },
    { name = "Retro CRT", path = shader_dir .. "crt.glsl" },
}
local shader_idx = 1
hl.bind("SUPER + ALT + G", function()
    shader_idx = (shader_idx % #shaders) + 1
    local s = shaders[shader_idx]
    hl.config({ decoration = { screen_shader = s.path } })
    hl.exec_cmd("caelestia shell ipc call toaster info 'Screen Shader' '" .. s.name .. "' 'auto_fix_high'")
end)

-- Restore Night Light state on boot
hl.on("hyprland.start", function()
    hl.exec_cmd(os.getenv("HOME") .. "/.config/caelestia/night-light.sh apply")
end)

-- One-Key Zen / Cinema Mode (Super + Alt + Z)
local zen_mode = false
local zen_saved = {}
hl.bind("SUPER + ALT + Z", function()
    zen_mode = not zen_mode
    if zen_mode then
        zen_saved = {
            gaps_in = hl.get_config("general.gaps_in"),
            gaps_out = hl.get_config("general.gaps_out"),
            border_size = hl.get_config("general.border_size"),
            rounding = hl.get_config("decoration.rounding"),
            blur = hl.get_config("decoration.blur.enabled"),
            dim = hl.get_config("decoration.dim_inactive"),
        }
        hl.config({
            general = { gaps_in = 0, gaps_out = 0, border_size = 0 },
            decoration = {
                rounding = 0,
                dim_inactive = false,
                blur = { enabled = false },
            },
        })
        hl.exec_cmd("sh -c '[ \"$(caelestia shell ipc call drawers isOpen bar)\" = \"1\" ] && caelestia shell ipc call drawers toggle bar || true'")
        hl.exec_cmd("caelestia shell ipc call toaster info 'Cinema Mode' 'Full-bleed focus enabled' 'movie'")
    else
        hl.config({
            general = {
                gaps_in = zen_saved.gaps_in or 5,
                gaps_out = zen_saved.gaps_out or 10,
                border_size = zen_saved.border_size or 3,
            },
            decoration = {
                rounding = zen_saved.rounding or 15,
                dim_inactive = (zen_saved.dim ~= nil) and zen_saved.dim or true,
                blur = { enabled = (zen_saved.blur ~= nil) and zen_saved.blur or true },
            },
        })
        hl.exec_cmd("caelestia shell ipc call toaster info 'Cinema Mode' 'Restored normal layout' 'desktop_windows'")
    end
end)
