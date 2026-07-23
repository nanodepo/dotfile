-- Hyprland config (Lua) — gruvbox theme
-- Документация: https://wiki.hypr.land/Configuring/Start/
-- Пример: https://github.com/hyprwm/Hyprland/blob/main/example/hyprland.lua


------------------
---- MONITORS ----
------------------

hl.monitor({ output = "eDP-1",    mode = "1920x1200", position = "1920x0", scale = 1 })
-- hl.monitor({ output = "eDP-1", mode = "disable" })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080", position = "0x0",    scale = 1 })


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "foot -c ~/.config/hypr/themes/gruvbox/foot.ini"
local fileManager = "nemo"
local menu        = "fuzzel"


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- hl.env("XCURSOR_SIZE",    "32")
-- hl.env("HYPRCURSOR_SIZE", "32")
hl.env("QT_QPA_PLATFORMTHEME",                "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("XDG_CURRENT_DESKTOP",                 "Hyprland")
hl.env("XDG_SESSION_TYPE",                    "wayland")
hl.env("XDG_SESSION_DESKTOP",                 "Hyprland")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR",         "1")
hl.env("QT_QPA_PLATFORM",                     "wayland")
-- hl.env("QT_QPA_PLATFORMTHEME",                "gtk3")


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("mako")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("eww daemon && eww open dashboard")
    -- hl.exec_cmd("hyprctl setcursor capitane-cursors-light 32")
    -- hl.exec_cmd("dbus-update-activation-environment --all")
    -- hl.exec_cmd("hyprpm reload -n")
end)


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = 4,

        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(d3869bff)", "rgba(83a598ff)" }, angle = 45 },
            inactive_border = "rgba(282828ff)",
        },

        resize_on_border = false,
        allow_tearing    = false,

        layout = "master",
    },

    decoration = {
        rounding = 8,

        active_opacity   = 0.86,
        inactive_opacity = 0.74,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 4,
            color        = 0xee1a1a1a, -- AARRGGBB, эквивалент rgba(1a1a1aee)
        },

        blur = {
            enabled  = true,
            size     = 4,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("myBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })

hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",      enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8,  bezier = "default" })
hl.animation({ leaf = "fade",        enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 6,  bezier = "default" })

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    master = {
        mfact             = 0.5,
        orientation       = "left",
        new_status        = "slave",
        allow_small_split = true,
    },
})

hl.config({
    misc = {
        force_default_wallpaper = 2,
        disable_hyprland_logo   = false,
        enable_anr_dialog       = false,
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = false,
        },

        float_switch_override_focus = 2,
        mouse_refocus               = true,
    },
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

-- Жесты. Базовая форма (fingers/direction/action) подтверждена документацией;
-- расширенные поля mod/scale перенесены из старого hyprlang-конфига —
-- проверьте, что Hyprland их принимает в вашей версии.
hl.gesture({ fingers = 3, direction = "vertical",   mod = "SUPER", scale = 1.5, action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exit())
hl.bind(mainMod .. " + Space",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + W",         hl.dsp.exec_cmd("~/.config/hypr/themes/gruvbox/waybar-toggle.sh"))
hl.bind(mainMod .. " + V",         hl.dsp.exec_cmd("cliphist list | fuzzel -d | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("grim -g \"$(slurp)\" - | swappy -f -"))
hl.bind(mainMod .. " + L",         hl.dsp.exec_cmd("hyprlock"))
-- hl.bind(mainMod .. " + A", hl.dsp.layout("hyprexpo:expo, toggle"))

hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd("phpstorm"))
hl.bind(mainMod .. " + F2", hl.dsp.exec_cmd("google-chrome-stable"))
hl.bind(mainMod .. " + F3", hl.dsp.exec_cmd("telegram-desktop"))
hl.bind(mainMod .. " + F4", hl.dsp.exec_cmd("nemo"))

hl.bind(mainMod .. " + Print",         hl.dsp.exec_cmd("hyprshot -m window"))
hl.bind("Print",                       hl.dsp.exec_cmd("hyprshot -m output"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("hyprshot -m region"))

hl.bind(mainMod .. " + O", hl.dsp.layout("addmaster"))
hl.bind(mainMod .. " + P", hl.dsp.layout("removemaster"))

hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- workspaces 1..10 (10 -> клавиша 0)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + F8",        hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Аудио (locked, для VOL +/- — ещё repeating)
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SINK@ toggle"),   { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 4%-"),    { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 4%+"),    { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_SOURCE@ toggle"), { locked = true })

-- Подсветка (locked)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e set 5%-"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e set 5%+"), { locked = true })


---------------
---- RULES ----
---------------

hl.window_rule({
    name    = "telegram",
    match   = { class = "org.telegram.desktop" },
    float   = true,
    size    = { 400, 800 },
    move    = { 1145, 145 },
    opacity = "1 override",
})

hl.window_rule({
    name  = "nemo-float",
    match = { class = "nemo" },
    float = true,
})

hl.window_rule({
    name  = "foot",
    match = { class = "foot" },
    float = true,
    size  = { 780, 550 },
})

hl.window_rule({
    name  = "open_file",
    match = { title = "(Open Files|Open File)" },
    float = true,
    size  = { 900, 600 },
})

hl.window_rule({
    name    = "chrome-opaque",
    match   = { class = "google-chrome" },
    opacity = "1 override",
})

hl.window_rule({
    name    = "steam-opaque",
    match   = { class = "steam" },
    opacity = "1 override",
})

-- Альтернативные правила opacity-override (были закомментированы в .conf):
-- hl.window_rule({ name = "pip-opaque",     match = { title = "Picture in picture" },    opacity = "1 override" })
-- hl.window_rule({ name = "tg-opaque",      match = { class = "org.telegram.desktop" }, opacity = "1 override" })
-- hl.window_rule({ name = "gimp-opaque",    match = { class = "gimp" },                  opacity = "1 override" })
-- hl.window_rule({ name = "blender-opaque", match = { class = "blender" },               opacity = "1 override" })

-- PhpStorm-правила (отключены в исходном .conf, оставлены здесь для справки):
-- hl.window_rule({
--     name  = "PhpStorm-main",
--     match = { class = "^jetbrains-.*$" },
--     float = false,
--     -- center = true,
--     -- opacity = "1 override",
-- })
--
-- hl.window_rule({
--     name             = "PhpStorm-popups",
--     match            = { class = "^jetbrains-.*$", modal = true },
--     float            = true,
--     no_initial_focus = true,
--     suppress_event   = "activatefocus",
-- })
--
-- hl.window_rule({
--     name             = "PhpStorm-tooltips",
--     match            = { class = "^jetbrains-.*$", title = ".*" },
--     float            = true,
--     no_initial_focus = true,
--     suppress_event   = "activatefocus",
-- })
