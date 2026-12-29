-- ~/.config/hypr/hyprland.lua - "Rofi" theme with traditional keybindings
-- bg-dark #1c1a19 | panel #e4e0d8 | stripe #d9d5cd | text #2e2e2e | muted #6b6860 | accent #7788a4

------------------
---- MONITORS ----
------------------
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

---------------------
---- MY PROGRAMS ----
---------------------
local terminal = "kitty"
local files    = "Thunar"
local browser  = "firefox"
local steam    = "flatpak run com.valvesoftware.Steam"
local LTspice  = 'wine "$HOME/.wine/drive_c/Program Files/ADI/LTspice/LTspice.exe"'
local Obsidian = "flatpak run md.obsidian.Obsidian"
local Motrix   = "flatpak run net.agalwood.Motrix"
local menu     = "rofi -show drun"
local mainMod  = "SUPER"

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaybg -i ~/.config/hypr/wallpaper.png -m fill")
    hl.exec_cmd("~/.config/wallmgr/wallmgr --restore")
end)

---------------------
---- ENVIRONMENT ----
---------------------
hl.env("XCURSOR_SIZE", "24")

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        gaps_in          = 4,
        gaps_out         = 10,
        border_size      = 2,
        col = {
            active_border   = "rgb(7788a4)",
            inactive_border = "rgb(d9d5cd)",
        },
        layout           = "dwindle",
        resize_on_border = true,
    },

    decoration = {
        rounding         = 0,
        active_opacity   = 1.0,
        inactive_opacity = 0.97,

        blur   = { enabled = false },
        shadow = { enabled = false },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = "rgb(1c1a19)",
        font_family              = "DejaVu Sans Mono",
    },

    input = {
        kb_layout    = "us,ara",
        kb_options   = "grp:alt_space_toggle",
        follow_mouse = 1,

        touchpad = {
            natural_scroll = true,
        },
    },
})

hl.curve("snap", { type = "bezier", points = { { 0.2, 0.9 }, { 0.3, 1.0 } } })

hl.animation({ leaf = "windows",    enabled = true, speed = 3, bezier = "snap", style = "popin 92%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3, bezier = "snap" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "snap", style = "fade" })

--------------------
---- WINDOW RULE ----
--------------------
-- ignore maximize requests from apps (fixes kitty opening maximized)
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

---------------------
---- KEYBINDINGS ----
---------------------
-- Core App Launchers
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(files))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd(steam))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(LTspice))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(Obsidian))
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd(Motrix))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("~/.config/wallmgr/wallmgr"))
hl.bind("SUPER + SHIFT + code:201", hl.dsp.exec_cmd("claude-desktop"))

-- QAL (Quick App Launcher)
hl.bind(mainMod .. " + O", hl.dsp.submap("quicklaunch"))

hl.define_submap("quicklaunch", function()
    hl.bind("t", function()
        hl.dispatch(hl.dsp.exec_cmd("flatpak run org.telegram.desktop"))
        hl.dispatch(hl.dsp.submap("reset"))
    end)
    hl.bind("v", hl.dsp.submap("vscode_wait"))
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))
end)

hl.define_submap("vscode_wait", function()
    hl.bind("s", function()
        hl.dispatch(hl.dsp.exec_cmd("/opt/vscode/code --no-sandbox"))
        hl.dispatch(hl.dsp.submap("reset"))
    end)
    hl.bind("escape", hl.dsp.submap("reset"))
    hl.bind("catchall", hl.dsp.submap("reset"))
end)

-- Window Management
hl.bind(mainMod .. " + C",     hl.dsp.window.close())
hl.bind(mainMod .. " + M",     hl.dsp.exit())
hl.bind(mainMod .. " + V",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P",     hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SPACE", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + F",     hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- Move Focus (Vim keys & Arrows)
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Number mode: "ws" = Super+N switches workspaces, "icons" = Super+N opens Waybar icon popups
local numMode = "ws"
local iconScripts = { "power.sh", "battery.sh", "volume.sh", "bluetooth.sh", "network.sh", "lang.sh" }

-- Save the mode to a file so Waybar's number indicator can read it, then refresh Waybar
local function setNumMode(mode)
    numMode = mode
    hl.exec_cmd('echo ' .. mode .. ' > "$XDG_RUNTIME_DIR/numode" && pkill -RTMIN+8 waybar')
end
setNumMode("ws")

for i = 1, 10 do
    local k = tostring(i % 10)
    hl.bind(mainMod .. " + " .. k, function()
        if numMode == "icons" and iconScripts[i] then
            hl.exec_cmd("~/.config/waybar/numpop.sh " .. iconScripts[i])
        else
            hl.dispatch(hl.dsp.focus({ workspace = tostring(i) }))
        end
    end)
    hl.bind(mainMod .. " + SHIFT + " .. k, hl.dsp.window.move({ workspace = tostring(i) }))
end

-- Toggle number mode with Alt+Shift (either side)
local function toggleNumMode()
    if numMode == "ws" then
        setNumMode("icons")
    else
        setNumMode("ws")
    end
end
hl.bind("ALT + Shift_L", toggleNumMode)
hl.bind("SHIFT + Alt_L", toggleNumMode)

-- Mouse Bindings
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })



-- Volume keys (system output, same as the Waybar volume menu)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/volkey.sh up"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/volkey.sh down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/volkey.sh mute"), { locked = true })
hl.bind("SUPER + P", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/project.sh"))

-- WORKSPACE SPLIT: 1-5 laptop, 6-10 second screen
for i = 1, 5 do hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1", default = (i == 1) }) end
for i = 6, 10 do hl.workspace_rule({ workspace = tostring(i), monitor = "HDMI-A-1", default = (i == 6) }) end

-- RESTORE LAPTOP SCREEN WHEN THE CABLE IS PULLED
hl.on("monitor.removed", function(mon)
  if mon.name ~= "eDP-1" then
    hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 1, disabled = false })
  end
end)

-- SCREENSHOTS: Print = screen, Shift+Print = region, Alt+Print = active window
hl.bind("Print", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/shot.sh full"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/shot.sh region"))
hl.bind("ALT + Print", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/shot.sh window"))

hl.bind("SUPER + CTRL + N", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/notif.sh"))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("~/.config/store/store"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/brightkey.sh up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/brightkey.sh down"), { locked = true, repeating = true })
