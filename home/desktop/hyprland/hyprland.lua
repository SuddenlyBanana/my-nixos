-- Functions and callbacks imported by the Home Manager-generated
-- hyprland.lua. Nix provides immutable executable paths in nix-paths.lua.
local paths = require("nix-paths")
local mod = "SUPER"

-- Hyprland's stock bindings, with commands adapted to the configured tools.
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(paths.kitty))
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mod .. " + M", hl.dsp.exec_cmd(paths.hyprshutdown))
hl.bind(mod .. " + SHIFT + M", hl.dsp.exec_cmd(paths.uwsm .. "stop"))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(paths.dolphin))
hl.bind(mod .. " + SPACE", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mod .. " + D", hl.dsp.exec_cmd(paths.wofi .. " --show drun"))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + TAB", hl.dsp.window.cycle_next())

hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))

hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
-- One workspace per scroll notch for rapid navigation.
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(paths.wpctl .. " set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(paths.wpctl .. " set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(paths.wpctl .. " set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd(paths.wpctl .. " set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(paths.brightnessctl .. " -e4 -n2 set 5%+"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(paths.brightnessctl .. " -e4 -n2 set 5%-"),
    { locked = true, repeating = true })
hl.bind("XF86KbdBrightnessUp", hl.dsp.exec_cmd(paths.brightnessctl .. " -d smc::kbd_backlight set 10%+"),
    { locked = true, repeating = true })
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd(paths.brightnessctl .. " -d smc::kbd_backlight set 10%-"),
    { locked = true, repeating = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(paths.playerctl .. " next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(paths.playerctl .. " play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(paths.playerctl .. " play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(paths.playerctl .. " previous"), { locked = true })
hl.bind("XF86Eject", hl.dsp.exec_cmd(paths.eject), { locked = true })

-- User bindings
hl.bind(mod .. " + L", hl.dsp.exec_cmd(paths.hyprlock))
hl.bind(mod .. " + SHIFT + C", hl.dsp.exec_cmd(
    paths.wayshot .. " --clipboard " .. paths.screenshot_directory .. " -g"
))
hl.bind(mod .. " + V", hl.dsp.exec_cmd(paths.cliphist .. " list | " .. paths.wofi
    .. " --dmenu | " .. paths.cliphist .. " decode | " .. paths.wl_copy))
hl.bind(mod .. " + ALT + escape", hl.dsp.exit())

-- Utilities opened from Waybar's tray are dialogs rather than tiled apps.
hl.window_rule({
    name = "float-network-connection-editor",
    match = { class = "^nm-connection-editor$" },
    float = true,
})
hl.window_rule({
    name = "float-pavucontrol",
    match = { class = "^org[.]pulseaudio[.]pavucontrol$" },
    float = true,
})
hl.window_rule({
    name = "float-blueman-manager",
    match = { class = "^[.]blueman-manager-wrapped$" },
    float = true,
})

for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

hl.on("hyprland.start", function()
    if os.getenv("UWSM_FINALIZE_VARNAMES") then
        hl.exec_cmd(paths.uwsm .. " finalize")
    end
    hl.exec_cmd(paths.wl_paste .. " --type text --watch " .. paths.cliphist .. " store")
    hl.exec_cmd(paths.wl_paste .. " --type image --watch " .. paths.cliphist .. " store")
end)
