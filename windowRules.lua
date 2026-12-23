--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

local suppressMaximizeRule = hl.window_rule({
  -- Ignore maximize requests from all apps. You'll probably like this.
  name           = "suppress-maximize-events",
  match          = { class = ".*" },

  suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
  -- Fix some dragging issues with XWayland
  name     = "fix-xwayland-drags",
  match    = {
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

hl.window_rule({
  name  = "zen-browser",
  match = { class = "zen" },

  float = true,
})

hl.window_rule({
  name        = "cursor-trail-overlay",
  match       = { title = "^(CursorTrail)$" },

  float       = true,
  pin         = true,
  border_size = 0,
  no_shadow   = true,
  no_blur     = true,
  no_focus    = true,
  no_anim     = true,
  move        = "0 32",      -- Start 32px below a top Waybar
  size        = "1920 1048", -- 1080 - 32px so it never overlaps Waybar
})
