-- ─── input ───

-- -------------------- gestures --------------------
hl.config({ gestures = { workspace_swipe_forever = true } })

hl.gesture({ fingers = 3, direction = "swipe",      action = "scroll_move" })
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })

-- -------------------- input --------------------
hl.config({
    input = {
        -- keyboard
        kb_layout           = "br",
        repeat_delay        = 200,
        repeat_rate         = 50,

        -- mouse
        sensitivity         = 0.70,
        accel_profile       = "flat",
        scroll_factor       = 1.2,

        -- focus
        follow_mouse        = 1,
        focus_on_close      = 2,
        mouse_refocus       = false,
        special_fallthrough = true,

        -- touchpad
        touchpad            = {
            scroll_factor = 1.2,
        },
    },
})
