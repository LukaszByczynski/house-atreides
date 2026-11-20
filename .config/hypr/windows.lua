-- Personal window rules and workspace layout.
-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/

-- Steam: let its windows exceed the max-size clamp and keep it tiled.
o.window({ class = "steam", title = "Steam" }, { no_max_size = true })
o.window({ class = "steam", title = "Friends List" }, { no_max_size = true })
o.window("steam", { float = false })
o.window({ initial_class = "^(steam).*" }, { workspace = "6" })
-- o.window("steam", { workspace = "4" })
o.window("steam", { opacity = "1 1" })
o.window("steam", { idle_inhibit = "fullscreen" })
o.window("steam", { no_initial_focus = true })
o.window({ class = "steam", title = "^(notificationtoasts).*" }, { no_focus = true })
o.window("steam_app_.*", { idle_inhibit = "fullscreen" })
o.window({ initial_class = "^(steam).*" }, { idle_inhibit = "fullscreen" })
o.window("mpv", {float = true})
-- Custom layout: Slack is always the left column, 30% wide; every other
-- window shares the right 70%, stacked top to bottom.
local SLACK_RATIO = 0.3
-- SUPER+J (togglesplit) moves Slack between the left column and the top row.
-- Alone, Slack fills the whole area.
local slack_on_top = false
hl.layout.register("slack_left", {
  layout_msg = function(ctx, msg)
    if msg == "togglesplit" then
      slack_on_top = not slack_on_top
      return true
    end
    return false
  end,
  recalculate = function(ctx)
    local slack, rest = nil, {}
    for _, target in ipairs(ctx.targets) do
      if target.window and target.window.class == "com.slack.Slack" then
        slack = target
      else
        table.insert(rest, target)
      end
    end

    if not slack then
      -- No Slack: SUPER+J flips between a row and a column of windows.
      local a = ctx.area
      for i, target in ipairs(rest) do
        if slack_on_top then
          target:place({ x = a.x, y = a.y + (i - 1) * a.h / #rest, w = a.w, h = a.h / #rest })
        else
          target:place({ x = a.x + (i - 1) * a.w / #rest, y = a.y, w = a.w / #rest, h = a.h })
        end
      end
      return
    end

    local a = ctx.area
    if #rest == 0 then
      slack:place(a)
      return
    end
    if slack_on_top then
      local h = a.h * SLACK_RATIO
      slack:place({ x = a.x, y = a.y, w = a.w, h = h })
      for i, target in ipairs(rest) do
        target:place({ x = a.x + (i - 1) * a.w / #rest, y = a.y + h, w = a.w / #rest, h = a.h - h })
      end
    else
      local w = a.w * SLACK_RATIO
      slack:place({ x = a.x, y = a.y, w = w, h = a.h })
      for i, target in ipairs(rest) do
        target:place({ x = a.x + w, y = a.y + (i - 1) * a.h / #rest, w = a.w - w, h = a.h / #rest })
      end
    end
  end,
})
-- Omarchy's saved per-workspace layout (dwindle) is applied after this file
-- loads and would win, so set the rule again once the config has settled.
local function use_slack_layout()
  hl.workspace_rule({ workspace = "1", layout = "lua:slack_left" })
end
use_slack_layout()
hl.timer(use_slack_layout, { type = "oneshot", timeout = 500 })

o.window("^firefox.*", { workspace = "1" })
o.window({ tag = "floating-window" }, { size = { 1920, 1080 } })

o.window("net.nokyan.Resources", { float = true })

-- Apps that open on their workspace without taking focus, now or on later activation requests.
local silent_windows = {
  { match = { class = "^(window)$" }, workspace = "4" },
  { match = "com.slack.Slack", workspace = "1" },
  { match = "Spotify", workspace = "3" },
  { match = "org.mozilla.Thunderbird", workspace = "2" },
  { match = "brave-browser", workspace = "5" },
}
for _, w in ipairs(silent_windows) do
  o.window(w.match, {
    workspace = w.workspace .. " silent",
    no_initial_focus = true,
    suppress_event = "activate activatefocus",
  })
end
