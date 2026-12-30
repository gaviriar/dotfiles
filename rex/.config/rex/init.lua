-- Rex config migrated from zellij (~/.config/zellij/config.kdl, clear-defaults=true:
-- only the file's own bindings were in effect, so only those are migrated).
-- Herdr, Ghostty and iTerm2 had nothing that maps to a Rex binding.
--
-- zellij's normal mode is Rex with no mode active. Its other modes are exclusive
-- Rex key modes: you stay in them until a binding returns you to normal mode.

rex.action{
  name  = "then_normal",
  title = "Run an action and return to normal mode",
  args  = { action = "string", args = "object?" },
  run   = function(ctx, args)
    rex.client.queue(args.action, args.args or {})
    rex.client.queue("client.mode.exit_all")
  end,
}

-- Normal mode ("", no Rex mode) and every zellij mode that became a Rex mode, except locked.
local ALL = { "", "pane", "tab", "resize", "move", "scroll", "session", "tmux", "agents" }

-- ALL minus the modes named, like zellij's shared_except.
local function except(...)
  local skip = {}
  for _, m in ipairs({ ... }) do skip[m] = true end
  local out = {}
  for _, m in ipairs(ALL) do
    if not skip[m] then out[#out + 1] = m end
  end
  return out
end

-- Bind key in each listed mode; "" binds it with no mode (zellij's normal mode).
local function bind_in(modes, key, action, args)
  for _, m in ipairs(modes) do
    rex.bind(m == "" and key or (m .. "/" .. key), action, args)
  end
end

---------------------------------------------------------------------------
-- shared_except "locked" (config.kdl:149-171): normal mode and every mode but locked
---------------------------------------------------------------------------
local unlocked = except()
bind_in(unlocked, "alt+left",  "pane.focus", { direction = "left" })          -- :150 MoveFocusOrTab
bind_in(unlocked, "alt+down",  "pane.focus", { direction = "down" })          -- :151
bind_in(unlocked, "alt+up",    "pane.focus", { direction = "up" })            -- :152
bind_in(unlocked, "alt+right", "pane.focus", { direction = "right" })         -- :153 MoveFocusOrTab
bind_in(unlocked, "ctrl+g",    "client.mode.enter", { name = "locked" })      -- :160
bind_in(unlocked, "alt+h",     "pane.focus", { direction = "left" })          -- :161 MoveFocusOrTab
bind_in(unlocked, "alt+i",     "client.tab.move", { direction = "backward" }) -- :162 MoveTab left
bind_in(unlocked, "alt+j",     "pane.focus", { direction = "down" })          -- :163
bind_in(unlocked, "alt+k",     "pane.focus", { direction = "up" })            -- :164
bind_in(unlocked, "alt+l",     "pane.focus", { direction = "right" })         -- :165 MoveFocusOrTab
bind_in(unlocked, "alt+n",     "pane.split", { direction = "auto" })          -- :166 NewPane
bind_in(unlocked, "alt+o",     "client.tab.move", { direction = "forward" })  -- :167 MoveTab right

---------------------------------------------------------------------------
-- Mode switches (config.kdl:172-192)
---------------------------------------------------------------------------
bind_in(except("move"),           "ctrl+h", "client.mode.enter", { name = "move" })    -- :173
bind_in(except("session"),        "ctrl+o", "client.mode.enter", { name = "session" }) -- :176
bind_in(except("scroll", "tmux"), "ctrl+b", "client.mode.enter", { name = "tmux" })    -- :179
bind_in(except("scroll"),         "ctrl+s", "client.mode.enter", { name = "scroll" })  -- :182
bind_in(except("tab"),            "ctrl+t", "client.mode.enter", { name = "tab" })     -- :185
bind_in(except("pane"),           "ctrl+p", "client.mode.enter", { name = "pane" })    -- :188
bind_in(except("resize"),         "ctrl+n", "client.mode.enter", { name = "resize" })  -- :191

-- enter and esc return to normal mode from every mode but locked (config.kdl:193-198)
local modes = except("")
bind_in(modes, "enter", "client.mode.exit_all") -- :194
bind_in(modes, "esc",   "client.mode.exit_all") -- :197

---------------------------------------------------------------------------
-- locked (config.kdl:2-4)
---------------------------------------------------------------------------
rex.bind("locked/ctrl+g", "client.mode.exit_all")                                       -- :3

---------------------------------------------------------------------------
-- pane (config.kdl:5-28, 199-201)
---------------------------------------------------------------------------
rex.bind("pane/left",   "pane.focus", { direction = "left" })                           -- :6
rex.bind("pane/down",   "pane.focus", { direction = "down" })                           -- :7
rex.bind("pane/up",     "pane.focus", { direction = "up" })                             -- :8
rex.bind("pane/right",  "pane.focus", { direction = "right" })                          -- :9
rex.bind("pane/c",      "then_normal", { action = "pane.rename" })                      -- :11
rex.bind("pane/d", "then_normal", { action = "pane.split", args = { direction = "down" } }) -- :12
rex.bind("pane/f",      "then_normal", { action = "pane.zoom" })                        -- :14
rex.bind("pane/h",      "pane.focus", { direction = "left" })                           -- :16
rex.bind("pane/j",      "pane.focus", { direction = "down" })                           -- :18
rex.bind("pane/k",      "pane.focus", { direction = "up" })                             -- :19
rex.bind("pane/l",      "pane.focus", { direction = "right" })                          -- :20
rex.bind("pane/n",      "then_normal", { action = "pane.split", args = { direction = "auto" } })  -- :21
rex.bind("pane/p",      "pane.focus_next")                                              -- :22 SwitchFocus
rex.bind("pane/ctrl+p", "client.mode.exit_all")                                         -- :23
rex.bind("pane/r",      "then_normal", { action = "pane.split", args = { direction = "right" } }) -- :24
rex.bind("pane/x",      "then_normal", { action = "pane.close" })                       -- :200

---------------------------------------------------------------------------
-- tab (config.kdl:29-56)
---------------------------------------------------------------------------
rex.bind("tab/left",   "client.tab.previous")                                           -- :30
rex.bind("tab/down",   "client.tab.next")                                               -- :31
rex.bind("tab/up",     "client.tab.previous")                                           -- :32
rex.bind("tab/right",  "client.tab.next")                                               -- :33
for i = 1, 9 do                                                                         -- :34-42
  rex.bind("tab/" .. i, "then_normal", { action = "client.tab.goto", args = { index = i } })
end
rex.bind("tab/b",      "then_normal", { action = "pane.move_to_new_tab" })              -- :45 BreakPane
rex.bind("tab/h",      "client.tab.previous")                                           -- :46
rex.bind("tab/j",      "client.tab.next")                                               -- :47
rex.bind("tab/k",      "client.tab.previous")                                           -- :48
rex.bind("tab/l",      "client.tab.next")                                               -- :49
rex.bind("tab/n",      "then_normal", { action = "client.tab.new" })                    -- :50
rex.bind("tab/r",      "then_normal", { action = "client.tab.rename" })                 -- :51
rex.bind("tab/ctrl+t", "client.mode.exit_all")                                          -- :53
rex.bind("tab/x",      "then_normal", { action = "client.tab.close" })                  -- :54

---------------------------------------------------------------------------
-- resize (config.kdl:57-74)
---------------------------------------------------------------------------
rex.bind("resize/left",   "pane.resize", { direction = "left" })                        -- :58
rex.bind("resize/down",   "pane.resize", { direction = "down" })                        -- :59
rex.bind("resize/up",     "pane.resize", { direction = "up" })                          -- :60
rex.bind("resize/right",  "pane.resize", { direction = "right" })                       -- :61
rex.bind("resize/h",      "pane.resize", { direction = "left" })                        -- :69
rex.bind("resize/j",      "pane.resize", { direction = "down" })                        -- :70
rex.bind("resize/k",      "pane.resize", { direction = "up" })                          -- :71
rex.bind("resize/l",      "pane.resize", { direction = "right" })                       -- :72
rex.bind("resize/ctrl+n", "client.mode.exit_all")                                       -- :73

---------------------------------------------------------------------------
-- move (config.kdl:75-88)
---------------------------------------------------------------------------
rex.bind("move/left",   "pane.move", { direction = "left" })                            -- :76
rex.bind("move/down",   "pane.move", { direction = "down" })                            -- :77
rex.bind("move/up",     "pane.move", { direction = "up" })                              -- :78
rex.bind("move/right",  "pane.move", { direction = "right" })                           -- :79
rex.bind("move/h",      "pane.move", { direction = "left" })                            -- :80
rex.bind("move/ctrl+h", "client.mode.exit_all")                                         -- :81
rex.bind("move/j",      "pane.move", { direction = "down" })                            -- :82
rex.bind("move/k",      "pane.move", { direction = "up" })                              -- :83
rex.bind("move/l",      "pane.move", { direction = "right" })                           -- :84

---------------------------------------------------------------------------
-- scroll (config.kdl:89-93, shared_among "scroll" "search" 202-222)
---------------------------------------------------------------------------
rex.bind("scroll/pagedown", "client.scroll.page_down")                                  -- :203
rex.bind("scroll/pageup",   "client.scroll.page_up")                                    -- :204
rex.bind("scroll/left",     "client.scroll.page_up")                                    -- :205
rex.bind("scroll/down",     "client.scroll.lines", { count = 1 })                       -- :206
rex.bind("scroll/up",       "client.scroll.lines", { count = -1 })                      -- :207
rex.bind("scroll/right",    "client.scroll.page_down")                                  -- :208
rex.bind("scroll/[",        "client.prompt.previous")                                   -- :209
rex.bind("scroll/]",        "client.prompt.next")                                       -- :210
rex.bind("scroll/ctrl+b",   "client.scroll.page_up")                                    -- :211
rex.bind("scroll/ctrl+c",   "then_normal", { action = "client.scroll.bottom" })         -- :212
rex.bind("scroll/d",        "client.scroll.pages", { count = 0.5 })                     -- :213
rex.bind("scroll/ctrl+f",   "client.scroll.page_down")                                  -- :214
rex.bind("scroll/h",        "client.scroll.page_up")                                    -- :215
rex.bind("scroll/j",        "client.scroll.lines", { count = 1 })                       -- :216
rex.bind("scroll/k",        "client.scroll.lines", { count = -1 })                      -- :217
rex.bind("scroll/l",        "client.scroll.page_down")                                  -- :218
rex.bind("scroll/ctrl+s",   "client.mode.exit_all")                                     -- :220
rex.bind("scroll/u",        "client.scroll.pages", { count = -0.5 })                    -- :221

---------------------------------------------------------------------------
-- session (config.kdl:101-148)
---------------------------------------------------------------------------
rex.bind("session/ctrl+o", "client.mode.exit_all")                                      -- :126

---------------------------------------------------------------------------
-- tmux (config.kdl:240-260, 199-201)
---------------------------------------------------------------------------
rex.bind("tmux/left",    "then_normal", { action = "pane.focus", args = { direction = "left" } })  -- :241
rex.bind("tmux/down",    "then_normal", { action = "pane.focus", args = { direction = "down" } })  -- :242
rex.bind("tmux/up",      "then_normal", { action = "pane.focus", args = { direction = "up" } })    -- :243
rex.bind("tmux/right",   "then_normal", { action = "pane.focus", args = { direction = "right" } }) -- :244
rex.bind("tmux/shift+'", "then_normal", { action = "pane.split", args = { direction = "down" } })  -- :246
rex.bind("tmux/shift+5", "then_normal", { action = "pane.split", args = { direction = "right" } }) -- :247
rex.bind("tmux/,",       "then_normal", { action = "client.tab.rename" })               -- :248
rex.bind("tmux/[",       "client.mode.enter", { name = "scroll" })                      -- :249
rex.bind("tmux/ctrl+b",  "then_normal", { action = "pane.send_key", args = { key = "ctrl+b" } }) -- :250 Write 2
rex.bind("tmux/c",       "then_normal", { action = "client.tab.new" })                  -- :251
rex.bind("tmux/h",       "then_normal", { action = "pane.focus", args = { direction = "left" } })  -- :252
rex.bind("tmux/j",       "then_normal", { action = "pane.focus", args = { direction = "down" } })  -- :253
rex.bind("tmux/k",       "then_normal", { action = "pane.focus", args = { direction = "up" } })    -- :254
rex.bind("tmux/l",       "then_normal", { action = "pane.focus", args = { direction = "right" } }) -- :255
rex.bind("tmux/n",       "then_normal", { action = "client.tab.next" })                 -- :256
rex.bind("tmux/o",       "pane.focus_next")                                             -- :257
rex.bind("tmux/p",       "then_normal", { action = "client.tab.previous" })             -- :258
rex.bind("tmux/z",       "then_normal", { action = "pane.zoom" })                       -- :259
rex.bind("tmux/x",       "then_normal", { action = "pane.close" })                      -- :200

---------------------------------------------------------------------------
-- Week planner: the weekly note is the task spine (nvim, far right), and every
-- #agent task in it gets its own Claude pane. The work is done by the `week` CLI
-- (<vault>/.claude/week-agents/week, linked as ~/.local/bin/week): run `week --help`.
--
--   ctrl+b a   enter agents mode, then:
--     s  show/hide the spine      w  jump to the spine     d  dispatch queued #agent tasks
--     n/j  next agent pane        p/k  previous agent pane  x  close the focused pane
---------------------------------------------------------------------------
local HOME  = os.getenv("HOME")
local VAULT = HOME .. "/Documents/obsidian/ricky-vault/ricky-vault"
local WEEK  = HOME .. "/.local/bin/week"
local WEEK_PATH = "/opt/homebrew/bin:" .. HOME .. "/.local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

-- Run `week ARGS...` from the block the action started in (or args.block, for the CLI:
-- `rex do week_dispatch block=<id>`); leave agents mode unless stay.
local function week(ctx, args, stay, opts)
  local block = (opts and opts.block) or ctx.block_id
  if not block then error("week: no focused block; pass block=<id>", 0) end
  local argv = { WEEK, "--block", block }
  for _, a in ipairs(args) do argv[#argv + 1] = a end
  local r, err = rex.exec(argv, { env = { PATH = WEEK_PATH, HOME = HOME }, timeout = 25 })
  if not stay and (ctx.origin == "key" or ctx.origin == "palette") then
    rex.client.queue("client.mode.exit_all")
  end
  if r == nil then error("week: " .. tostring(err), 0) end
  if not r.ok then error((r.stderr ~= "" and r.stderr) or r.stdout, 0) end
  return { output = r.stdout }
end

rex.action{
  name = "week_spine_toggle", title = "Week: Show/Hide Task Spine", category = "Week",
  keywords = "weekly note agents nvim",
  args = { block = "string?" },
  run = function(ctx, a) return week(ctx, { "spine", "toggle" }, false, a) end,
}
rex.action{
  name = "week_spine_focus", title = "Week: Jump to Task Spine", category = "Week",
  args = { block = "string?" },
  run = function(ctx, a) return week(ctx, { "spine", "focus" }, false, a) end,
}
rex.action{
  name = "week_dispatch", title = "Week: Dispatch #agent Tasks", category = "Week",
  keywords = "claude agents weekly",
  args = { block = "string?" },
  run = function(ctx, a) return week(ctx, { "dispatch" }, false, a) end,
}
rex.action{
  name = "week_agent_next", title = "Week: Next Agent Pane", category = "Week",
  args = { block = "string?" },
  run = function(ctx, a) return week(ctx, { "focus", "next" }, true, a) end,
}
rex.action{
  name = "week_agent_prev", title = "Week: Previous Agent Pane", category = "Week",
  args = { block = "string?" },
  run = function(ctx, a) return week(ctx, { "focus", "prev" }, true, a) end,
}
rex.action{
  name = "agents_mode", title = "Week: Agents Mode", category = "Week",
  run = function()
    rex.client.queue("client.mode.exit_all")
    rex.client.queue("client.mode.enter", { name = "agents" })
  end,
}

rex.bind("tmux/a",   "agents_mode")
rex.bind("agents/s", "week_spine_toggle")
rex.bind("agents/w", "week_spine_focus")
rex.bind("agents/d", "week_dispatch")
rex.bind("agents/n", "week_agent_next")
rex.bind("agents/j", "week_agent_next")
rex.bind("agents/p", "week_agent_prev")
rex.bind("agents/k", "week_agent_prev")
rex.bind("agents/x", "then_normal", { action = "pane.close" })

-- Bring the spine back after a restart: nvim isn't a built-in resume rule, so trust
-- it only when it's editing a weekly note.
rex.set("resume.trust.week-spine", {
  command = { "nvim", rex.match.under(VAULT .. "/Areas/Weekly") },
  detect  = true,
})

---------------------------------------------------------------------------
-- Every zellij mode keeps you in it until a binding returns to normal mode.
---------------------------------------------------------------------------
for _, m in ipairs({ "locked", "pane", "tab", "resize", "move", "scroll", "session", "tmux", "agents" }) do
  rex.mode(m, { exclusive = true })
end
