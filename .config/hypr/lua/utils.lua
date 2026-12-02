-- ─── utils ───
local mainMod = "SUPER"

-- ─── startup ───
hl.on("hyprland.start", function()
    hl.exec_cmd("~/.config/hypr/scripts/quickshell.sh start")
    hl.exec_cmd("python3 -B ~/.config/quickshell/scripts/wallpapers.py restore")
    hl.exec_cmd("hyprsunset -t 2900 -g 100")
    hl.exec_cmd("swaync")
    hl.exec_cmd("bash ~/.config/hypr/scripts/utils.sh spotify-listener")
    hl.exec_cmd("python3 -B ~/.config/hypr/scripts/media.py image --install")
end)

-- ─── microphone ───
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })

-- ─── next track ───
local f1_press_id, f1_held = 0, false

hl.bind("F1", function()
    f1_press_id = f1_press_id + 1
    local id = f1_press_id
    f1_held = false
    hl.timer(function()
        if id == f1_press_id and not f1_held then
            f1_held = true
            hl.exec_cmd("playerctl play-pause")
        end
    end, { timeout = 400, type = "oneshot" })
end, { locked = true })

hl.bind("F1", function()
    if not f1_held then
        hl.exec_cmd("python3 -B ~/.config/hypr/scripts/media.py next")
    end
    f1_held = true
end, { locked = true, release = true })

-- ─── clipboard.sh ───
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("~/.config/hypr/scripts/clipboard.sh"),        { locked = true })
hl.bind("ALT + V",         hl.dsp.exec_cmd("~/.config/hypr/scripts/clipboard.sh images"), { locked = true })

-- ─── swaync ───
hl.bind(mainMod .. " + N",         hl.dsp.exec_cmd("swaync-client -t"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client -C && ~/.config/hypr/scripts/quickshell.sh notify -1 2000 0 '🔔 Notifications cleared'"))

-- ─── quickshell hub ───
-- hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("~/.config/hypr/scripts/quickshell.sh ipc panels toggle"), { description = "Open Hub" })
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("~/.config/hypr/scripts/quickshell.sh ipc hub toggle"), { description = "Open quick settings" })

-- ─── websites.sh ───
local useIntegratedMangaReader = true
local mangaAction = useIntegratedMangaReader and "manga-reader" or "manga"

hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("~/.config/hypr/scripts/websites.sh"))
hl.bind("ALT + M",              hl.dsp.exec_cmd("~/.config/hypr/scripts/websites.sh " .. mangaAction))

-- ─── utils.sh ───
local brightness_down = "~/.config/hypr/scripts/utils.sh brightness down"
local brightness_up   = "~/.config/hypr/scripts/utils.sh brightness up"
local sunset_down     = "~/.config/hypr/scripts/utils.sh sunset down"
local sunset_up       = "~/.config/hypr/scripts/utils.sh sunset up"
local toggle_cmd      = "~/.config/hypr/scripts/utils.sh toggle"

hl.bind(mainMod .. " + Y", hl.dsp.exec_cmd("~/.config/hypr/scripts/utils.sh record"), { dont_inhibit = true, allow_input_capture = true })
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd("bash ~/.config/hypr/scripts/utils.sh video"))
hl.bind("F2",              hl.dsp.exec_cmd(brightness_down), { repeating = true })
hl.bind("F3",              hl.dsp.exec_cmd(brightness_up),   { repeating = true })
hl.bind("ALT + F2",        hl.dsp.exec_cmd(sunset_down),     { repeating = true })
hl.bind("ALT + F3",        hl.dsp.exec_cmd(sunset_up),       { repeating = true })
hl.bind("F9",              hl.dsp.exec_cmd(toggle_cmd))

-- ─── volume ───
local vol_mute = "~/.config/hypr/scripts/quickshell.sh volume mute"
local vol_down = "~/.config/hypr/scripts/quickshell.sh volume down"
local vol_up   = "~/.config/hypr/scripts/quickshell.sh volume up"

-- hl.bind("F6",               hl.dsp.exec_cmd(vol_mute),                                         { repeating = true })
-- hl.bind("F7",               hl.dsp.exec_cmd(vol_down),                                         { repeating = true })
-- hl.bind("F8",               hl.dsp.exec_cmd(vol_up),                                           { repeating = true })
hl.bind("F6",                   hl.dsp.exec_cmd(vol_mute), { repeating = true, transparent = true })
hl.bind("F7",                   hl.dsp.exec_cmd(vol_down), { repeating = true, transparent = true })
hl.bind("F8",                   hl.dsp.exec_cmd(vol_up),   { repeating = true, transparent = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(vol_mute), { repeating = true, transparent = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(vol_down), { repeating = true, transparent = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(vol_up),   { repeating = true, transparent = true })

-- ─── playerctl ───
hl.bind("ALT + K",        hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("ALT + J",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("ALT + H",        hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- ─── media.py ───
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd("python3 -B ~/.config/hypr/scripts/media.py"),       { locked = true })
hl.bind(mainMod .. " + G",  hl.dsp.exec_cmd("python3 -B ~/.config/hypr/scripts/media.py music"), { locked = true })
hl.bind("ALT + F1",         hl.dsp.exec_cmd("python3 -B ~/.config/hypr/scripts/media.py stop"),  { locked = true })
hl.bind("ALT + G",          hl.dsp.exec_cmd("python3 -B ~/.config/hypr/scripts/media.py video"))

-- ─── quickshell timer ───
hl.bind(mainMod .. " + U", function()
    hl.notification.create({ text = "󰔟 Timer started (waiting 2s)...", timeout = 2000, icon = "info" })
    hl.timer(function()
        hl.notification.create({ text = "󰄬 Timer completed (2s elapsed)!", timeout = 3000, icon = "ok" })
    end, { timeout = 2000, type = "oneshot" })
end)

-- ─── quickshell window switcher ───
local switcherHeld = false
hl.bind("ALT + Escape", function()
    switcherHeld = true
    hl.exec_cmd("~/.config/hypr/scripts/quickshell.sh ipc windowSwitcher next")
end, { repeating = true, description = "Window switcher: next window" })
hl.bind("ALT_L", function()
    if switcherHeld then
        switcherHeld = false
        hl.exec_cmd("~/.config/hypr/scripts/quickshell.sh ipc windowSwitcher acceptHeld")
    end
end, { release = true, non_consuming = true, ignore_mods = true, description = "Window switcher: confirm on Alt release" })

-- ─── cycle ───
hl.bind(mainMod .. " + SUPER_L", function()
    local active_ws = hl.get_active_workspace()
    local active_id = active_ws and active_ws.id or 1
    local valid = {}
    for _, ws in ipairs(hl.get_workspaces()) do
        if ws.id > 0 and ws.windows > 0 then
            table.insert(valid, ws.id)
        end
    end
    table.sort(valid)
    if #valid <= 1 then return end
    local next_ws = valid[1]
    for i, id in ipairs(valid) do
        if id == active_id then
            next_ws = valid[(i % #valid) + 1]
            break
        end
    end
    hl.dispatch(hl.dsp.focus({ workspace = next_ws }))
end, { release = true })

-- ─── scratchpads ───
local scratchpad_apps = {
    ["special:thunar"] = function(class) return class == "thunar" end,
    ["special:kitty"] = function(class) return class == "kitty-float" end,
    ["special:mpv"] = function(class) return class == "mpv" end,
    ["special:telegram"] = function(class)
        return class:match("^telegram") or class:match("^org%.telegram%.")
    end,
}

local function move_window_silently(w, workspace)
    hl.dispatch(hl.dsp.window.move({
        workspace = workspace,
        window = "address:" .. w.address,
        follow = false,
    }))
end

local function move_to_active_workspace(w)
    local active_ws = hl.get_active_workspace()
    move_window_silently(w, tostring(active_ws and active_ws.id or 1))
end

local function find_window_by_class(class)
    for _, w in ipairs(hl.get_windows()) do
        if w.class == class then
            return w
        end
    end
    return nil
end

local function is_mpv_special_open()
    local sp = hl.get_active_special_workspace()
    return sp and (sp.name == "special:mpv" or sp.id == "special:mpv")
end

hl.on("window.open", function(w)
    local belongs = w.workspace and scratchpad_apps[w.workspace.name]
    if belongs and w.class and not belongs(string.lower(w.class)) then
        move_to_active_workspace(w)
    end
    local sp = hl.get_active_special_workspace()
    local sp_check = sp and scratchpad_apps[sp.name]
    if sp_check and w.class and not sp_check(string.lower(w.class)) then
        hl.dispatch(hl.dsp.workspace.toggle_special(sp.name:sub(9)))
    end
end)

hl.on("workspace.active", function()
    local special = hl.get_active_special_workspace()
    if special and (special.name == "special:thunar" or special.name == "special:kitty" or special.name == "special:telegram") then
        hl.dispatch(hl.dsp.workspace.toggle_special(special.name:sub(9)))
    end
end)

hl.bind(mainMod .. " + T", hl.dsp.workspace.toggle_special("thunar"))
hl.bind("ALT + Q",         hl.dsp.workspace.toggle_special("kitty"))
hl.bind("ALT + T",         hl.dsp.workspace.toggle_special("telegram"))

hl.bind(mainMod .. " + W", function()
    local is_special_open = is_mpv_special_open()

    for _, w in ipairs(hl.get_windows()) do
        if w.workspace and w.workspace.name == "special:mpv" and w.class ~= "mpv" then
            move_to_active_workspace(w)
        end
    end

    if is_special_open then
        hl.dispatch(hl.dsp.workspace.toggle_special("mpv"))
        return
    end

    local mpv_win = find_window_by_class("mpv")
    if not mpv_win then
        hl.dispatch(hl.dsp.workspace.toggle_special("mpv"))
        return
    end

    local active_ws = hl.get_active_workspace()
    local is_on_active = mpv_win.workspace and active_ws and (
        mpv_win.workspace.id == active_ws.id or mpv_win.workspace.name == active_ws.name
    )

    if is_on_active or (mpv_win.workspace and mpv_win.workspace.name ~= "special:mpv") then
        move_window_silently(mpv_win, "special:mpv")
    end
    if not is_on_active then
        hl.dispatch(hl.dsp.workspace.toggle_special("mpv"))
    end
end)

hl.bind("ALT + W", function()
    local is_special_open = is_mpv_special_open()
    local mpv_win = find_window_by_class("mpv")

    if mpv_win then
        if mpv_win.workspace and mpv_win.workspace.name == "special:mpv" and not is_special_open then
            hl.dispatch(hl.dsp.workspace.toggle_special("mpv"))
        end
        hl.dispatch(hl.dsp.window.fullscreen({
            window = "address:" .. mpv_win.address,
            action = "toggle",
        }))
    else
        hl.dispatch(hl.dsp.workspace.toggle_special("mpv"))
    end
end)

-- hl.bind(mainMod .. " + F", function()
--     local ff_win = nil
--     for _, w in ipairs(hl.get_windows()) do
--         if w.class and string.lower(w.class) == "firefox" and not (w.title and string.find(string.lower(w.title), "picture%-in%-picture")) then
--             ff_win = w
--             break
--         end
--     end
--     if ff_win then
--         hl.dispatch(hl.dsp.focus({ window = "address:" .. ff_win.address }))
--     else
--         hl.dispatch(hl.dsp.exec_cmd("firefox"))
--     end
-- end)

-- ─── workspace notify ───
local show_workspace_notify = true
local show_workspace_mem    = false

local ws_icons = { [1] = "➊", [2] = "➋", [3] = "➌", [4] = "➍", [5] = "➎", [6] = "➏", [7] = "➐", [8] = "➑", [9] = "➒", [10] = "➓" }
local class_names = {
    ["org.telegram.desktop"] = "telegram",
    ["dev.zed.zed"] = "zed",
    ["org.pwmt.zathura"] = "zathura",
    ["zathura"] = "zathura",
    ["brave-browser"] = "brave",
    ["code-oss"] = "code",
    ["kitty"] = "kitty",
    ["kitty-float"] = "kitty",
    ["firefox"] = "firefox",
    ["librewolf"] = "firefox",
    ["zen"] = "zen",
    ["zen-browser"] = "zen",
    ["thunar"] = "thunar",
    ["mpv"] = "mpv",
    ["spotify"] = "spotify",
}

local class_icons = {
    ["kitty"] = "󰄛",
    ["firefox"] = "󰈹",
    ["librewolf"] = "󰈹",
    ["zen"] = "󰈹",
    ["brave"] = "󰖟",
    ["telegram"] = "󰅣",
    ["code"] = "󰨞",
    ["zed"] = "󰞷",
    ["thunar"] = "󰉋",
    ["mpv"] = "󰕼",
    ["zathura"] = "󰈦",
    ["spotify"] = "󰓇",
}

local function get_proc_mem(pid)
    if not pid or pid <= 0 then return nil end
    local f = io.open("/proc/" .. pid .. "/status", "r")
    if not f then return nil end
    local rss = nil
    for line in f:lines() do
        local val = line:match("^VmRSS:%s+(%d+)%s+kB")
        if val then
            rss = tonumber(val)
            break
        end
    end
    f:close()
    if not rss then return nil end
    local mb = rss / 1024
    if mb >= 1024 then
        return string.format("%.2f GB", mb / 1024)
    end
    return string.format("%.0f MB", mb)
end

local function shell_quote(text)
    return "'" .. text:gsub("'", "'\\''") .. "'"
end

hl.on("workspace.active", function(ws)
    if not show_workspace_notify then return end

    local ws_label = ws_icons[ws.id] or ("󰣇  " .. tostring(ws.name or ws.id))
    local text = ws_label
    local heading = ws_label
    local app_class = ""
    local w = hl.get_active_window()
    if w and w.class and w.class ~= "" then
        local raw = string.lower(w.class)
        local cls = class_names[raw] or raw
        app_class = w.class
        heading = ws_label .. "  " .. cls
        local icon = class_icons[cls] or class_icons[raw] or ""
        text = ws_label .. " " .. icon .. "  " .. cls
        if show_workspace_mem then
            local mem = get_proc_mem(w.pid)
            if mem then
                text = text .. "\n󰘚  " .. mem
            end
        end
    end
    text = text .. "\n" .. os.date("%H:%M:%S")
    hl.exec_cmd("~/.config/hypr/scripts/quickshell.sh workspace " .. shell_quote(text) .. " " .. shell_quote(app_class) .. " " .. shell_quote(heading))
end)
