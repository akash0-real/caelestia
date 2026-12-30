pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Components
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Scheme
import qs.components
import qs.components.controls
import qs.components.widgets
import qs.modules.nexus.common

PageBase {
    id: root

    property bool nightLightEnabled: false
    property int nightLightStrength: 45
    readonly property int nightLightTemp: 6500 - root.nightLightStrength * 45

    property bool scrollingLayout: false
    property bool verticalScrolling: true
    property string activeShader: "off"
    property bool cinemaMode: false

    readonly property list<var> shaderOptions: [
        { label: "Off", value: "off" },
        { label: "Vibrance Boost", value: "vibrance" },
        { label: "Warm Night", value: "warm" },
        { label: "Monochrome Focus", value: "monochrome" },
        { label: "Retro CRT", value: "crt" }
    ]

    function applyNightLight() {
        Quickshell.execDetached(["/home/akash/.config/caelestia/night-light.sh", "set", root.nightLightEnabled ? "1" : "0", String(root.nightLightStrength)]);
    }

    Component.onCompleted: {
        nightLightStatusProc.running = true;
        hyprFeaturesStatusProc.running = true;
    }

    readonly property list<var> transitionOptions: [
        { label: "Hyprland Cycle (5 Animations)", value: WallpaperTransition.Iris },
        { label: "Crossfade", value: WallpaperTransition.Crossfade },
        { label: "Directional Wipe", value: WallpaperTransition.DirectionalWipe },
        { label: "Ink Splash", value: WallpaperTransition.InkSplash },
        { label: "Inkwell Drop", value: WallpaperTransition.InkwellDrop },
        { label: "Zoom Blur Pull", value: WallpaperTransition.ZoomBlurPull },
        { label: "Perlin Noise", value: WallpaperTransition.Perlin },
        { label: "Smoke", value: WallpaperTransition.Smoke },
        { label: "Morph", value: WallpaperTransition.Morph },
        { label: "Glitch", value: WallpaperTransition.Glitch },
        { label: "Voronoi Shatter", value: WallpaperTransition.VoronoiShatter },
        { label: "Chromatic Bloom", value: WallpaperTransition.ChromaticBloom },
        { label: "Plasma Flow", value: WallpaperTransition.PlasmaFlow }
    ]

    title: Tr.tr("Wallpaper & style")

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.large

        Process {
            id: hyprFeaturesStatusProc

            command: ["/home/akash/.config/caelestia/hypr-features.sh", "status"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const parts = text.trim().split(/\s+/);
                    if (parts.length >= 3) {
                        root.scrollingLayout = parts[0] === "scrolling";
                        root.activeShader = parts[1];
                        root.cinemaMode = parts[2] === "1";
                        if (parts.length >= 4)
                            root.verticalScrolling = parts[3] === "down" || parts[3] === "up";
                    }
                }
            }
        }

        Process {
            id: nightLightStatusProc

            command: ["/home/akash/.config/caelestia/night-light.sh", "status"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const parts = text.trim().split(/\s+/);
                    if (parts.length >= 2) {
                        root.nightLightEnabled = parts[0] === "1";
                        const s = parseInt(parts[1], 10);
                        if (!isNaN(s))
                            root.nightLightStrength = Math.max(0, Math.min(100, s));
                    }
                }
            }
        }

        Timer {
            id: nightLightDebounce

            interval: 45
            repeat: false
            onTriggered: root.applyNightLight()
        }

        Variants {
            id: transitionVariants

            model: root.transitionOptions

            MenuItem {
                required property var modelData

                text: modelData.label
                icon: modelData.value === GlobalConfig.background.wallpaperTransition ? "check" : ""
                activeIcon: "animation"
            }
        }

        Variants {
            id: shaderVariants

            model: root.shaderOptions

            MenuItem {
                required property var modelData

                text: modelData.label
                icon: modelData.value === root.activeShader ? "check" : ""
                activeIcon: "auto_fix_high"
            }
        }

        ClipRect {
            id: wallWrapper

            Layout.alignment: Qt.AlignHCenter
            implicitWidth: {
                const screen = root.nState.screen;
                return implicitHeight / screen.height * screen.width;
            }
            implicitHeight: {
                const screen = root.nState.screen;
                const cWidth = root.cappedWidth;
                return Math.min(Math.round(cWidth * 0.4), cWidth / screen.width * screen.height);
            }

            color: Colours.tPalette.surfaceContainer
            radius: Tokens.rounding.large

            Loader {
                anchors.centerIn: parent
                opacity: Config.background.wallpaperEnabled ? 0 : 1
                active: opacity > 0

                sourceComponent: ColumnLayout {
                    spacing: Tokens.spacing.extraSmall

                    MaterialIcon {
                        Layout.alignment: Qt.AlignHCenter
                        text: "hide_image"
                        color: Colours.palette.onSurfaceVariant
                        fontStyle: Tokens.font.icon.extraLarge
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Tr.tr("Wallpaper disabled")
                        color: Colours.palette.onSurfaceVariant
                        font: Tokens.font.body.large
                    }
                }

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }
            }

            WallpaperImpl {
                anchors.fill: parent
                opacity: Config.background.wallpaperEnabled ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.SlowEffects
                    }
                }
            }
        }

        ButtonRow {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.small

            IconTextButton {
                icon: "wallpaper"
                text: Tr.tr("Wallpapers")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                disabled: !Config.background.wallpaperEnabled
                onClicked: root.nState.openSubPage(1) // Wallpaper page
            }

            IconTextButton {
                icon: "palette"
                text: Tr.tr("Colours")
                font: Tokens.font.body.large
                isRound: true
                shapeMorph: true
                type: IconTextButton.Tonal
                horizontalPadding: Tokens.padding.extraLarge
                verticalPadding: Tokens.padding.medium
                onClicked: root.nState.openSubPage(3) // Colours page
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall / 2

            ToggleRow {
                first: true
                text: Tr.tr("Display wallpaper")
                checked: Config.background.wallpaperEnabled
                onToggled: GlobalConfig.background.wallpaperEnabled = checked
            }

            SelectRow {
                label: Tr.tr("Wallpaper transition")
                subtext: GlobalConfig.background.wallpaperTransition === WallpaperTransition.Iris
                    ? Tr.tr("Cycles Top-Left, Top-Right, Bottom Grow, Diagonal Wave & Outer")
                    : Tr.tr("Animation played when switching wallpapers")
                menuItems: transitionVariants.instances
                active: menuItems.find(i => i.modelData.value === GlobalConfig.background.wallpaperTransition) ?? menuItems[0]
                fallbackIcon: "animation"
                fallbackText: "Hyprland Cycle"
                onSelected: item => GlobalConfig.background.wallpaperTransition = item.modelData.value
            }

            SliderRow {
                icon: "speed"
                label: Tr.tr("Animation speed")
                value: Math.min(1, Math.max(0, (GlobalConfig.appearance.anim.durations.scale - 0.25) / 2.25))
                valueLabel: `${GlobalConfig.appearance.anim.durations.scale.toFixed(2)}×`
                onMoved: v => GlobalConfig.appearance.anim.durations.scale = Math.round((0.25 + v * 2.25) * 20) / 20
            }

            ToggleRow {
                text: Tr.tr("Transparency")
                // TRANSLATORS: %1/%2 = opacity values from 0 to 1 for the base surface and layered surfaces
                subtext: Tr.tr("Base %1, layers %2").arg(Tokens.transparency.base.toFixed(2)).arg(Tokens.transparency.layers.toFixed(2))
                checked: Tokens.transparency.enabled
                onToggled: GlobalConfig.appearance.transparency.enabled = checked
            }

            SliderRow {
                visible: Tokens.transparency.enabled
                icon: "opacity"
                label: Tr.tr("Base transparency")
                value: GlobalConfig.appearance.transparency.base
                valueLabel: `${Math.round(value * 100)}%`
                onMoved: v => GlobalConfig.appearance.transparency.base = v
            }

            SliderRow {
                visible: Tokens.transparency.enabled
                icon: "layers"
                label: Tr.tr("Layer transparency")
                value: GlobalConfig.appearance.transparency.layers
                valueLabel: `${Math.round(value * 100)}%`
                onMoved: v => GlobalConfig.appearance.transparency.layers = v
            }

            ToggleRow {
                text: Tr.tr("Blur")
                subtext: Tr.tr("Blur shell surfaces")
                disabled: !Tokens.transparency.enabled
                checked: Tokens.transparency.blurEnabled
                onToggled: GlobalConfig.appearance.transparency.blurEnabled = checked
            }

            ToggleRow {
                text: Tr.tr("Night light")
                subtext: root.nightLightEnabled
                    ? Tr.tr("Warm display · %1K (%2%)").arg(root.nightLightTemp).arg(root.nightLightStrength)
                    : Tr.tr("Reduce blue light for night viewing")
                checked: root.nightLightEnabled
                onToggled: {
                    root.nightLightEnabled = checked;
                    root.applyNightLight();
                }
            }

            SliderRow {
                visible: root.nightLightEnabled
                icon: "wb_twilight"
                label: Tr.tr("Night light strength")
                value: root.nightLightStrength / 100
                valueLabel: `${root.nightLightStrength}% · ${root.nightLightTemp}K`
                onMoved: v => {
                    root.nightLightStrength = Math.round(v * 100);
                    nightLightDebounce.restart();
                }
            }

            SelectRow {
                label: Tr.tr("Screen shader")
                subtext: Tr.tr("Live GPU display filter (Super + Alt + G)")
                menuItems: shaderVariants.instances
                active: menuItems.find(i => i.modelData.value === root.activeShader) ?? menuItems[0]
                fallbackIcon: "auto_fix_high"
                fallbackText: "Off"
                onSelected: item => {
                    root.activeShader = item.modelData.value;
                    Quickshell.execDetached(["/home/akash/.config/caelestia/hypr-features.sh", "shader", root.activeShader]);
                }
            }

            ToggleRow {
                text: Tr.tr("Scrolling layout (this workspace)")
                subtext: root.scrollingLayout
                    ? (root.verticalScrolling ? Tr.tr("Vertical Niri scrolling · Super + Alt + L") : Tr.tr("Horizontal Niri scrolling · Super + Alt + L"))
                    : Tr.tr("Dwindle tiling · affects only active workspace")
                checked: root.scrollingLayout
                onToggled: {
                    root.scrollingLayout = checked;
                    Quickshell.execDetached(["/home/akash/.config/caelestia/hypr-features.sh", "layout", checked ? "scrolling" : "dwindle"]);
                }
            }

            ToggleRow {
                visible: root.scrollingLayout
                text: Tr.tr("Vertical scrolling")
                subtext: root.verticalScrolling
                    ? Tr.tr("Tiles windows vertically (Super + Up / Down)")
                    : Tr.tr("Tiles windows horizontally (Super + Left / Right)")
                checked: root.verticalScrolling
                onToggled: {
                    root.verticalScrolling = checked;
                    Quickshell.execDetached(["/home/akash/.config/caelestia/hypr-features.sh", "scroll-dir", checked ? "down" : "right"]);
                }
            }

            ToggleRow {
                text: Tr.tr("Cinema / Zen mode")
                subtext: Tr.tr("Full-bleed zero gaps, borders, and blur (Super + Alt + Z)")
                checked: root.cinemaMode
                onToggled: {
                    root.cinemaMode = checked;
                    Quickshell.execDetached(["/home/akash/.config/caelestia/hypr-features.sh", "zen", checked ? "1" : "0"]);
                }
            }

            ToggleRow {
                last: true
                text: Tr.tr("Dark theme")
                checked: Colours.mode === ColoursImpl.Dark
                onToggled: Colours.setMode(checked ? ColoursImpl.Dark : ColoursImpl.Light)
            }
        }
    }
}
