-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/Configuring/Start/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- Main display (Samsung 27" 1440p @144Hz), positioned to the right
hl.monitor({
    output   = "HDMI-A-1",
    mode     = "2560x1440@144",
    position = "1920x0",
    scale    = 1.0,
    transform = 0,
    mirror    = ""
})

-- Laptop panel, vertically centered against the main display: (1440-1080)/2 = 180
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60",
    position = "0x180",
    scale    = 1.0,
})


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "ghostty"
local fileManager = "thunar"
local menu        = "rofi -show run -sidebar-mode"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function () 
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

hl.on("hyprland.start", function ()
  hl.exec_cmd("waybar")
  hl.exec_cmd("dunst")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("swayosd-server")
  hl.exec_cmd("hyprsunset")
  hl.exec_cmd("solaar -w hide")
  hl.exec_cmd("thunar --daemon")
  hl.exec_cmd("/usr/lib/bluetooth/obexd --nodetach --auto-accept --root=\"$HOME/Bluetooth-Inbox\"")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 1,
        gaps_out = 2,

        border_size = 2,

        col = {
            active_border   = { colors = {"rgba(33ccffee)", "rgba(00ff99ee)"}, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = false,

        layout = "master",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 3,
            passes    = 1,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})


----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = -1,    -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = false, -- If true disables the random hyprland logo / anime girl background. :(
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us,rs",
        kb_variant = ",latin",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- apps
hl.bind(mainMod .. " + return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + D", hl.dsp.layout("togglesplit"))    -- dwindle only (moved off J, was conflicting)
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))  -- lock screen, no-op if already locked
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ action = "toggle" }))

-- Move focus with mainMod + arrow keys, and mainMod + J/semicolon (left/right)
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Tiled (non-floating, non-scratchpad) traversal across the whole workspace, i3-style:
-- step through the tabs of the current group first, then continue into the next
-- group/window (ordered left→right, then top→bottom), wrapping around at the ends.
local function collect_tiled_stops(ws)
    local stops, seen = {}, {}
    for _, win in ipairs(ws:get_windows()) do
        if not win.floating then
            local g = win.group
            local members, rep, key
            if g and g.size > 0 then
                members = g.members
                rep = g.current or win          -- the visible tab, so its position is accurate
                key = members[1].address        -- identify a group by its first member
            else
                members = { win }
                rep = win
                key = win.address
            end
            if not seen[key] then
                seen[key] = true
                stops[#stops + 1] = { key = key, members = members, rep = rep, x = rep.at.x, y = rep.at.y }
            end
        end
    end
    table.sort(stops, function(a, b)
        if a.x ~= b.x then return a.x < b.x end
        return a.y < b.y
    end)
    return stops
end

local function cycle_tiled(w, forward)
    local g = w.group

    -- 1) Still room inside the current group: just step the tab.
    if g and g.size > 1 then
        local idx = g.current_index
        if forward and idx < g.size then
            hl.dispatch(hl.dsp.group.next())
            return
        elseif not forward and idx > 1 then
            hl.dispatch(hl.dsp.group.prev())
            return
        end
    end

    -- 2) At the edge of the group (or not grouped): hop to the neighbouring group/window.
    local stops = collect_tiled_stops(w.workspace)
    local n = #stops
    if n == 0 then return end

    local cur_key = (g and g.size > 0) and g.members[1].address or w.address
    local cur = 1
    for i, s in ipairs(stops) do
        if s.key == cur_key then cur = i; break end
    end

    local target = forward and stops[(cur % n) + 1] or stops[((cur - 2) % n) + 1]

    hl.dispatch(hl.dsp.focus({ window = "address:" .. target.rep.address }))
    if #target.members > 1 then
        -- Entering a group: land on its first tab going right, last tab going left.
        hl.dispatch(hl.dsp.group.active({ index = forward and 1 or #target.members }))
    end
end

-- Cycle group tabs with wrap (works for floating groups too).
-- Falls back to normal directional focus when not in a group.
local function cycle_group_or_focus(direction)
    local w = hl.get_active_window()
    if not w then return end

    -- Tiled window on a normal workspace: walk the whole workspace, not just one group.
    if not w.floating and not (w.workspace and w.workspace.special) then
        cycle_tiled(w, direction == "right")
        return
    end

    local before = w.address

    if direction == "left" then
        hl.dispatch(hl.dsp.group.prev())
    else
        hl.dispatch(hl.dsp.group.next())
    end

    local after = hl.get_active_window()
    local moved = after and after.address and after.address ~= before

    if moved then
        return -- successfully moved inside the group
    end

    -- Did not move: either at the edge of a group, or not in a group.
    -- Try wrap inside the group first.
    if direction == "right" then
        hl.dispatch(hl.dsp.group.active({ index = 1 })) -- first tab
    else
        hl.dispatch(hl.dsp.group.active({ index = 50 })) -- clamps to last tab
    end

    after = hl.get_active_window()
    moved = after and after.address and after.address ~= before

    if moved then
        return -- wrapped inside the group
    end

    -- Not in a multi-window group → normal spatial focus
    hl.dispatch(hl.dsp.focus({ direction = direction }))
end

hl.bind(mainMod .. " + j", function()
    cycle_group_or_focus("left")
end)

hl.bind(mainMod .. " + semicolon", function()
    cycle_group_or_focus("right")
end)

-- Move the active window: reorder inside its group while there is room, then cross over
-- into the neighbouring group (or out of the group / past a plain window) at the edge.
-- Floating and scratchpad windows keep the plain in-group reorder.
local function move_window_or_cross_group(forward)
    local w = hl.get_active_window()
    if not w then return end

    if w.floating or (w.workspace and w.workspace.special) then
        hl.dispatch(hl.dsp.group.move_window({ forward = forward }))
        return
    end

    local g = w.group
    if g and g.size > 1 then
        local idx = g.current_index
        if (forward and idx < g.size) or (not forward and idx > 1) then
            hl.dispatch(hl.dsp.group.move_window({ forward = forward }))
            return
        end
    end

    -- At the edge of the group (or not grouped): group-aware directional move enters a
    -- group sitting in that direction, otherwise leaves the group / moves past the window.
    hl.dispatch(hl.dsp.window.move({ direction = forward and "right" or "left", group_aware = true }))
end

hl.bind(mainMod .. " + SHIFT + j", function()
    move_window_or_cross_group(false)
end)

hl.bind(mainMod .. " + SHIFT + semicolon", function()
    move_window_or_cross_group(true)
end)

-- Pull active window out of its group → becomes a normal window beside the group
hl.bind(mainMod .. " + SHIFT + g", hl.dsp.window.move({ out_of_group = true }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + minus",         hl.dsp.workspace.toggle_special("magic"))

-- Toggle active window in/out of the "magic" scratchpad
hl.bind(mainMod .. " + SHIFT + minus", function()
  local w = hl.get_active_window()
  if not w then return end

  local ws = w.workspace
  local on_scratch = ws and (ws.name == "special:magic" or tostring(ws.name):match("^special:magic"))

  if on_scratch then
    -- Pull it back out to the currently active regular workspace
    hl.dispatch(hl.dsp.window.move({
      workspace = hl.get_active_workspace()
    }))
  else
    -- Send it to the scratchpad
    hl.dispatch(hl.dsp.window.move({
      workspace = "special:magic"
    }))
  end
end)

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness — via SwayOSD for the on-screen popup
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"),      { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),{ locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("swayosd-client --brightness raise"),         { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("swayosd-client --brightness lower"),         { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-------------------
-- SCREENSHOTS ---
-------------------

-- Print: select region → copy to clipboard
hl.bind("Print",
    hl.dsp.exec_cmd([[grim -g "$(slurp)" - | wl-copy]])
)

-- Shift+Print: select region → annotate in Satty
hl.bind("SHIFT + Print",
    hl.dsp.exec_cmd([[grim -g "$(slurp)" - | satty --filename -]])
)

-- Super+Print: full screen → clipboard
hl.bind(mainMod .. " + Print",
    hl.dsp.exec_cmd([[grim - | wl-copy]])
)

-- Ctrl+Print: full screen → save to file
hl.bind("CTRL + Print",
    hl.dsp.exec_cmd([[mkdir -p ~/Pictures/Screenshots && grim ~/Pictures/Screenshots/$(date +'%Y-%m-%d_%H-%M-%S').png]])
)

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Group (tabbed) keybinds
hl.bind(mainMod .. " + G",       hl.dsp.group.toggle())   -- make current window a group / dissolve it
hl.bind(mainMod .. " + Tab",     hl.dsp.group.next())     -- next window in the group
hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.group.prev()) -- previous window in the group
hl.bind(mainMod .. " + SHIFT + G",   hl.dsp.group.lock()) -- lock group (no new windows auto-join)

hl.config({
    binds = {
        movefocus_cycles_groupfirst = true,
        window_direction_monitor_fallback = false,
    },
    group = {
        auto_group = true,
        insert_after_current = true,
        groupbar = {
            enabled = true,
            disable_when_only = true,
            font_size = 11,
            gradients = true,
            ["col.active"] = "rgba(89b4faee)",
            ["col.inactive"] = "rgba(45475aee)",
        },
    },
})

-- Force terminals to start as (or join) a group
hl.window_rule({
    match = { class = "^(kitty|Alacritty|foot|org.wezfurlong.wezterm|com.mitchellh.ghostty)$" },
    group = "set",
})

hl.window_rule({
    name  = "satty-float",
    match = { class = "com.gabm.satty" },
    float = true,
})

hl.window_rule({
  name = "showmethekey",
  match = { class = "one.alynx.showmethekey" },
  float = true,
  pin = true,
  border_size = 0,
  no_shadow = true,
  no_blur = true,
  move = { "(monitor_w - window_w) / 2", "monitor_h - window_h - 60" },
})

hl.window_rule({
  name = "thunar",
  match = { class = "thunar" },
  size = { "window_w * 1.8", "window_h * 1.5" },
  float = true
})

hl.window_rule({
  name = "Bluetooth File Transfer",
  match = { class = "blueman-sendto" },
  float = true
})

hl.window_rule({
  name = "pavucontrol",
  match = { class = "org.pulseaudio.pavucontrol" },
  size = { "window_w * 1.8", "window_h * 1.5" },
  float = true
})

hl.window_rule({
  name = "bluetoothctl",
  match = { title = "bluetoothctl" },
  float = true
})

hl.window_rule({
  name = "btop",
  match = { title = "btop" },
  float = true
})

hl.window_rule({
  name = "htop",
  match = { title = "htop" },
  float = true
})

hl.window_rule({
  name = "iwctl",
  match = { title = "iwctl" },
  float = true
})

hl.window_rule({
  name = "About Nightly",
  match = { title = "About Nightly" },
  float = true
})
