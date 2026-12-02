-- ─── env ───
local env_vars = {
    -- cursor
    XCURSOR_THEME                       = "Vanilla-DMZ",
    XCURSOR_SIZE                        = "24",
    HYPRCURSOR_SIZE                     = "24",

    -- session
    XDG_CURRENT_DESKTOP                 = "Hyprland",
    XDG_SESSION_DESKTOP                 = "Hyprland",
    XDG_SESSION_TYPE                    = "wayland",

    -- toolkit
    GDK_BACKEND                         = "wayland,x11,*",
    QT_QPA_PLATFORM                     = "wayland;xcb",
    CLUTTER_BACKEND                     = "wayland",

    -- qt
    QT_AUTO_SCREEN_SCALE_FACTOR         = "1",
    QT_QPA_PLATFORMTHEME                = "qt6ct",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1",

    -- gtk
    GTK_THEME                           = "adw-gtk3-dark",

    -- apps
    SDL_VIDEODRIVER                     = "wayland,x11",
    ELECTRON_OZONE_PLATFORM_HINT        = "auto",

    -- misc
    NO_AT_BRIDGE                        = "1",
}

for k, v in pairs(env_vars) do
    hl.env(k, v)
end
