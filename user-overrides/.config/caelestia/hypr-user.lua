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

-- Smart floating utility windows (clean centered cards instead of hijacking tiling)
hl.window_rule({
    match = { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol|nm-connection-editor|nwg-look)$" },
    float = true,
    center = true,
    size = "55% 60%",
})

-- App shortcuts & toggles
hl.bind("SUPER + A", hl.dsp.exec_cmd("app2unit -- antigravity"))
hl.bind("SUPER + ALT + S", hl.dsp.exec_cmd("caelestia shell ipc call drawers toggle bar"))
