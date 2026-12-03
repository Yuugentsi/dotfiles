-- ─── autostart ───
-- quickshell hyprsunset swaync mpv playerctl

-- -------------------- start --------------------
hl.on("hyprland.start", function()
    -- ----- clipboard -----
    hl.exec_cmd("wl-clip-persist --clipboard regular")
    hl.exec_cmd("setsid -f wl-paste --type text --watch cliphist store")
    hl.exec_cmd("setsid -f wl-paste --type image --watch cliphist store")

    -- ----- devices -----
    hl.exec_cmd("udiskie --automount --notify --no-tray")
    hl.exec_cmd("sleep 5 && bluetoothctl devices Trusted | awk '{print $2}' | xargs -r -n1 bluetoothctl connect")

    -- ----- disabled -----
    -- hl.exec_cmd("hypridle")
    -- hl.exec_cmd("waybar")
    -- hl.exec_cmd("sleep 5 && spotify")
    -- hl.exec_cmd("thunar -q; thunar --daemon")
    -- hl.exec_cmd("fish -c 'mp3 --background'")
    -- hl.exec_cmd("GSETTINGS_BACKEND=dconf gsettings set org.gnome.desktop.interface cursor-theme 'Vanilla-DMZ'")
end)

-- -------------------- wallhaven --------------------
local wallhaven_set = true
local wallhaven_blur = false

local wallhaven = [=[
url=$(tr -d '\r\n '); [[ $url == *wallhaven.cc/w/* ]] || exit
last=$XDG_RUNTIME_DIR/wallhaven; [[ $url == "$(<"$last")" ]] 2>/dev/null && exit; echo "$url" > "$last"
img=$(gallery-dl -d ~/0/pictures/wallpapers "$url" | tail -n1); img=${img#\# }
[[ -f $img ]] || exec hyprctl notify 3 4000 0 "󰸉 download failed"
$set || exec hyprctl notify 1 4000 0 "󰸉 downloaded"
if $blur; then
    out=~/.local/state/hyprpaper/blur-${img##*/}.png
    magick "$img" -blur 0x15 -modulate 60 "$out" && img=$out
fi
sed -i "s|path = .*|path = $img|" ~/.config/hypr/hyprpaper.conf
hyprctl hyprpaper wallpaper ",$img" && hyprctl notify 1 4000 0 "󰸉 wallpaper set"
]=]

hl.on("hyprland.start", function()
    hl.exec_cmd("wl-paste --type text --watch bash -c 'set=" .. tostring(wallhaven_set) .. " blur=" .. tostring(wallhaven_blur) .. "\n" .. wallhaven:gsub("'", [['\'']]) .. "'")
end)

-- -------------------- single mpv / zathura --------------------
hl.on("window.open", function(opened_win)
    local class = string.lower(opened_win.class or "")
    if class == "spotify" then hl.exec_cmd("playerctl --player=spotify play") end
    if class == "mpv" then hl.exec_cmd("pkill -f '^mpv --no-config --no-video --audio-display=no' 2>/dev/null || true") end
    local target = class == "mpv" and "mpv" or (class == "zathura" or class == "org.pwmt.zathura") and "zathura"
    if not target then return end
    for _, w in ipairs(hl.get_windows()) do
        local other_class = string.lower(w.class or "")
        if w.address ~= opened_win.address and (other_class == target or (target == "zathura" and other_class == "org.pwmt.zathura")) then
            hl.dispatch(hl.dsp.window.close({ window = w }))
        end
    end
end)

-- -------------------- gtk bookmarks --------------------
hl.on("hyprland.start", function()
    hl.exec_cmd([[bash -c '
        bookmarks="$HOME/.config/gtk-3.0/bookmarks"
        if [ ! -e "$bookmarks" ]; then
            mkdir -p "$HOME/.config/gtk-3.0" "$HOME/Downloads" "$HOME/0" \
                "$HOME/0/documents" "$HOME/0/music" "$HOME/0/pictures" "$HOME/0/videos" || exit
            set -o noclobber
            printf "%s\n" "file://$HOME/.config/" "file://$HOME/Downloads/" \
                "file://$HOME/0" "file://$HOME/0/documents" "file://$HOME/0/music" \
                "file://$HOME/0/pictures" "file://$HOME/0/videos" > "$bookmarks"
        fi
    ']])
end)

-- -------------------- shutdown --------------------
hl.on("hyprland.shutdown", function()
    hl.exec_cmd("pkill -x 'kitty|firefox|zen-browser|librewolf|brave-origin|hypridle|hyprpaper|swaync|waybar'; pkill -f 'utils.sh spotify-listener'")
end)

-- -------------------- social --------------------
local social = [=[
url=$(tr -d '\r\n ')
[[ $url =~ ^https?://(www\.)?(instagram\.com/([^/]+/)?(p|reel|reels|tv)/|(twitter|x)\.com/[^/]+/status/) ]] || exit
last=$XDG_RUNTIME_DIR/social; [[ $url == "$(<"$last")" ]] 2>/dev/null && exit; echo "$url" > "$last"
dir=~/w; mkdir -p "$dir"
if gallery-dl -D "$dir" "$url" >/dev/null 2>&1 || yt-dlp -q -P "$dir" "$url" >/dev/null 2>&1; then
    hyprctl notify 1 4000 0 "󰇚 downloaded"
else
    hyprctl notify 3 4000 0 "󰇚 download failed"
fi
]=]

hl.on("hyprland.start", function()
    hl.exec_cmd("wl-paste --type text --watch bash -c '" .. social:gsub("'", [['\'']]) .. "'")
end)
