-- ─── windowrules ───
local transparent = true

-- -------------------- layers --------------------
hl.layer_rule({ name = "rofi",           match = { namespace = "rofi" },             dim_around = true, blur = true, ignore_alpha = 0.08 })
hl.layer_rule({ name = "waybar",         match = { namespace = "waybar" },           blur = true })
hl.layer_rule({ name = "dynamic-island", match = { namespace = "^dynamic-island$" }, blur = true, ignore_alpha = 0.08 })

-- -------------------- general --------------------
hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "modal-dialogs-dim",        match = { modal = true }, dim_around = true })
hl.window_rule({ name = "rofi",                     match = { class = "rofi" }, no_anim = true })

hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- -------------------- opacity --------------------
local function opacity(value)
    return value .. " override " .. value .. " override " .. value .. " override"
end

if transparent then
    hl.window_rule({ name = "telegram-opacity", match = { class = "(?i)(telegram.*|org\\.telegram\\..*)" }, opacity = opacity("0.75") })
    hl.window_rule({ name = "spotify-opacity",  match = { class = "(?i)spotify" },                         opacity = opacity("0.6") })
else
    hl.window_rule({ name = "opaque", match = { class = ".*" }, opacity = opacity("1.0") })
end

hl.window_rule({
    name    = "no-blur",
    match   = { class = "(?i)(firefox|brave.*|chromium|zen|code-oss|bitwarden|zathura|org\\.pwmt\\.zathura)" },
    no_blur = true,
})

-- -------------------- apps --------------------
hl.window_rule({ name = "zathura",           match = { class = "(zathura|org\\.pwmt\\.zathura)" }, fullscreen = true })
hl.window_rule({ name = "spotify",           match = { class = "(?i)spotify" },     workspace = "9 silent", fullscreen = true })
hl.window_rule({ name = "hyprland-run",      match = { class = "hyprland-run" },    float = true, move = "20 monitor_h-120" })
hl.window_rule({ name = "steam-popups",      match = { class = "steam", title = "(Friends List|Steam - News|Settings|Music Player|Screenshot Uploader|Steam Guard)" }, float = true })
hl.window_rule({ name = "steam-games",       match = { class = "steam_app_.*" },    idle_inhibit = "focus", confine_pointer = true, immediate = true })
hl.window_rule({ name = "zed",               match = { class = "dev.zed.Zed" },     size = "960 580", center = true, border_size = 0 })
hl.window_rule({ name = "swayimg",           match = { class = "swayimg" },         float = true, center = true, size = "(monitor_w*0.45) (monitor_h*0.55)", border_size = 0 })
hl.window_rule({ name = "kitty-float",       match = { class = "kitty-float" },     float = true, center = true, size = "(monitor_w*0.55) (monitor_h*0.60)" })
hl.window_rule({ name = "thunar",            match = { class = "(?i)thunar" },      float = true, center = true, size = "900 650", border_size = 0 })
hl.window_rule({ name = "blueman-manager",   match = { class = "blueman-manager" }, float = true, center = true, size = "600 450", border_size = 0, dim_around = true })

hl.window_rule({
    name              = "mpv",
    match             = { class = "mpv" },
    float             = true,
    size              = "280 158",
    move              = "monitor_w-300 20",
    keep_aspect_ratio = true,
    border_size       = 0,
})

-- -------------------- picture-in-picture --------------------
hl.window_rule({
    name  = "pip",
    match = { title = "(Picture-in-Picture|Picture-in-picture|Picture in picture)" },
    float = true,
    pin   = true,
    size  = "245 136",
    move  = "monitor_w-265 103",
})

-- -------------------- dialogs --------------------
hl.window_rule({
    name       = "thunar-dialogs",
    match      = { class = "(?i)thunar", title = "(?i)(Rename|Create|Delete|Properties|Bulk).*" },
    float      = true,
    center     = true,
    size       = "(monitor_w*0.35) (monitor_h*0.3)",
    dim_around = true,
    no_anim    = true,
})

hl.window_rule({
    name        = "portal-file-picker",
    match       = { class = "(?i).*xdg-desktop-portal.*|.*portal.*" },
    float       = true,
    center      = true,
    size        = "820 560",
    border_size = 0,
    dim_around  = true,
    no_blur     = true,
    no_anim     = true,
    stay_focused = true,
})

hl.window_rule({
    name        = "browser-dialogs",
    match       = {
        class = "(?i)(zen.*|firefox.*|librewolf.*|brave.*|chromium.*|google-chrome.*)",
        title = "(?i).*(save|open|upload|send|file|picker|wants to save|choose|enter name).*",
    },
    float       = true,
    center      = true,
    size        = "820 560",
    border_size = 0,
    dim_around  = true,
    no_anim     = true,
    stay_focused = true,
})

hl.window_rule({
    name           = "telegram-media-viewer",
    match          = { class = "(?i)(telegram.*|org\\.telegram\\..*)", title = "^Media viewer$" },
    float          = true,
    center         = true,
    size           = "(monitor_w*0.70) (monitor_h*0.75)",
    suppress_event = "fullscreen maximize",
    opacity        = opacity("1.0"),
    rounding       = 14,
    border_size    = 0,
    dim_around     = true,
    animation      = "popin 85%",
})

-- -------------------- mpv --------------------
hl.on("window.fullscreen", function(win)
    if win and win.class == "mpv" and not win.fullscreen then
        local mon = hl.get_active_monitor()
        local mon_w = (mon and mon.size and mon.size.x) or (mon and mon.width) or 1400
        hl.dispatch(hl.dsp.window.resize({ x = 280, y = 158, window = win }))
        hl.dispatch(hl.dsp.window.move({ x = mon_w - 300, y = 20, window = win }))
    end
end)

-- -------------------- workspaces --------------------
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]s[false]",   gaps_out = 0, gaps_in = 0 })
--hl.workspace_rule({ workspace = "6", layout = "master" })
--hl.workspace_rule({ workspace = "7", layout = "master" })

local workspace_autostart = {
    ["5"]                = "brave-origin",
    ["8"]                = "thunar",
    ["9"]                = "spotify",
    ["special:thunar"]   = "thunar",
    ["special:kitty"]    = "kitty --class kitty-float",
    ["special:mpv"]      = "mpv --force-window --idle --fs",
    ["special:telegram"] = "Telegram",
}

hl.on("workspace.created", function(workspace)
    local command = workspace_autostart[workspace.name]
    if workspace.is_empty and command then
        hl.exec_cmd(command)
    end
end)

-- -------------------- borderless --------------------
local borderless = {
    hl.window_rule({ name = "no-gaps-wtv1", match = { float = false, workspace = "w[tv1]s[false]" }, border_size = 0, rounding = 0 }),
    hl.window_rule({ name = "no-gaps-f1",   match = { float = false, workspace = "f[1]s[false]" },   border_size = 0, rounding = 0 }),
}

local sharing = false
local last_share = 0

local function set_borderless(enabled)
    for _, rule in ipairs(borderless) do
        if rule and rule.set_enabled then
            rule:set_enabled(enabled)
        end
    end
end

local share_timer = hl.timer(function()
    if sharing and os.time() - last_share >= 2 then
        sharing = false
        set_borderless(true)
    end
end, { timeout = 500, type = "repeat" })

hl.on("screenshare.state", function(active)
    if not active then return end
    last_share = os.time()
    if not sharing then
        sharing = true
        set_borderless(false)
    end
end)
