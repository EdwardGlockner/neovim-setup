local wezterm = require("wezterm")
local config = wezterm.config_builder()

local bash = "C:/Program Files/Git/bin/bash.exe"
local docs = wezterm.home_dir:gsub("\\", "/") .. "/Documents/"

config.default_prog = { bash, "-l" }
config.default_cwd = docs
config.color_scheme = "rose-pine"

-- Each project opens as a tab running nvim in its folder. The list is kept in a separate file:
--   return { { "name", "C:/path/to/folder" }, ... }
local projects_file = wezterm.home_dir .. "/.wezterm-projects.lua"
wezterm.add_to_config_reload_watch_list(projects_file)
local found, projects = pcall(dofile, projects_file)
if not found then
  wezterm.log_warn("no project list: " .. tostring(projects))
  projects = {}
end

config.launch_menu = {}
for _, p in ipairs(projects) do
  table.insert(config.launch_menu, {
    label = p[1],
    cwd = p[2],
    args = { bash, "-l", "-c", "nvim; exec bash" },
  })
end

-- Tabs and windows close without asking.
config.window_close_confirmation = "NeverPrompt"
config.skip_close_confirmation_for_processes_named = {
  "bash.exe", "sh.exe", "cmd.exe", "powershell.exe", "pwsh.exe",
  "nvim.exe", "node.exe", "python.exe", "claude.exe", "git.exe",
}

-- Tab titles show the folder the tab is in. It is read from the Neovim pane, which reports it:
-- for a pane that does not, WezTerm walks the process list at every redraw of the tab bar.
wezterm.on("format-tab-title", function(tab)
  local source = tab.active_pane
  for _, pane in ipairs(tab.panes) do
    if pane.title == "nvim" then
      source = pane
      break
    end
  end
  local name = source.title
  local cwd = source.current_working_dir
  if cwd then
    local path = type(cwd) == "userdata" and cwd.file_path or tostring(cwd)
    name = path:gsub("[/\\]+$", ""):match("([^/\\]+)$") or name
  end
  return " " .. (tab.tab_index + 1) .. ": " .. name .. " "
end)

-- The launcher has fixed keys, so Tab is translated to the arrow keys while it is open.
local act = wezterm.action
-- Neovim sets its pane title to "nvim". Pane keys pressed there go to Neovim, which moves
-- between its own windows first and asks WezTerm for the next pane at the edge.
local function in_nvim(pane)
  return pane:get_title() == "nvim" or (pane:get_foreground_process_name() or ""):find("nvim") ~= nil
end

local directions = { h = "Left", j = "Down", k = "Up", l = "Right" }

local function alt_move(key)
  return {
    key = key,
    mods = "ALT",
    action = wezterm.action_callback(function(window, pane)
      if in_nvim(pane) then
        window:perform_action(act.SendKey({ key = key, mods = "ALT" }), pane)
      else
        window:perform_action(act.ActivatePaneDirection(directions[key]), pane)
      end
    end),
  }
end

config.keys = {
  alt_move("h"), alt_move("j"), alt_move("k"), alt_move("l"),
  -- Alt+Shift+h/l moves the divider between panes
  { key = "h", mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Left", 20 }) },
  { key = "l", mods = "ALT|SHIFT", action = act.AdjustPaneSize({ "Right", 20 }) },
  -- Ctrl+w then h/j/k/l from a pane that is not Neovim (Claude). A lone pane keeps Ctrl+w.
  {
    key = "w",
    mods = "CTRL",
    action = wezterm.action_callback(function(window, pane)
      if in_nvim(pane) or #pane:tab():panes() < 2 then
        window:perform_action(act.SendKey({ key = "w", mods = "CTRL" }), pane)
      else
        window:perform_action(act.ActivateKeyTable({ name = "panes", one_shot = true, timeout_milliseconds = 2000 }), pane)
      end
    end),
  },
  { key = "w", mods = "CTRL|SHIFT", action = act.CloseCurrentTab({ confirm = false }) },
  {
    key = "p",
    mods = "CTRL|SHIFT",
    action = act.Multiple({
      act.ActivateKeyTable({ name = "launcher", one_shot = false, timeout_milliseconds = 60000 }),
      act.ShowLauncherArgs({ flags = "FUZZY|LAUNCH_MENU_ITEMS" }),
    }),
  },
}

config.key_tables = {
  panes = {
    { key = "h", action = act.ActivatePaneDirection("Left") },
    { key = "h", mods = "CTRL", action = act.ActivatePaneDirection("Left") },
    { key = "j", action = act.ActivatePaneDirection("Down") },
    { key = "j", mods = "CTRL", action = act.ActivatePaneDirection("Down") },
    { key = "k", action = act.ActivatePaneDirection("Up") },
    { key = "k", mods = "CTRL", action = act.ActivatePaneDirection("Up") },
    { key = "l", action = act.ActivatePaneDirection("Right") },
    { key = "l", mods = "CTRL", action = act.ActivatePaneDirection("Right") },
  },
  launcher = {
    { key = "Tab", action = act.SendKey({ key = "DownArrow" }) },
    { key = "Tab", mods = "SHIFT", action = act.SendKey({ key = "UpArrow" }) },
    { key = "Enter", action = act.Multiple({ act.PopKeyTable, act.SendKey({ key = "Enter" }) }) },
    { key = "Escape", action = act.Multiple({ act.PopKeyTable, act.SendKey({ key = "Escape" }) }) },
  },
}

-- Saves the open tabs and reopens them at the next start. One line per window or tab:
--   window
--   tab <active> <nvim> <claude> <folder>
local session_file = wezterm.home_dir .. "/.local/share/wezterm/session.txt"
local session_interval = 5

local function pane_folder(pane)
  local cwd = pane:get_current_working_dir()
  if not cwd then
    return docs
  end
  local path = type(cwd) == "userdata" and cwd.file_path or tostring(cwd):gsub("^file://", "")
  return (path:gsub("^/(%a:)", "%1"):gsub("([^:])/+$", "%1"))
end

local function session_snapshot()
  local lines = {}
  for _, window in ipairs(wezterm.mux.all_windows()) do
    table.insert(lines, "window")
    for _, info in ipairs(window:tabs_with_info()) do
      local main, nvim, claude = info.tab:active_pane(), 0, 0
      for _, pane in ipairs(info.tab:panes()) do
        if pane:get_user_vars().role == "claude" then
          claude = 1
        elseif in_nvim(pane) then
          main, nvim = pane, 1
        end
      end
      table.insert(lines, ("tab %d %d %d %s"):format(info.is_active and 1 or 0, nvim, claude, pane_folder(main)))
    end
  end
  return table.concat(lines, "\n")
end

local function session_read()
  local file = io.open(session_file, "r")
  if not file then
    return ""
  end
  local text = file:read("*a"):gsub("%s+$", "")
  file:close()
  return text
end

-- Counts the tabs plus the Neovim and Claude panes in a saved state.
local function session_size(text)
  local size = 0
  for nvim, claude in text:gmatch("tab %d (%d) (%d)") do
    size = size + 1 + tonumber(nvim) + tonumber(claude)
  end
  return size
end

-- Anything opened is written at once. Something that disappeared is only written when it is
-- still gone a few seconds later: at a start panes are still on their way back, and at a
-- shutdown programs end one by one.
local function session_save()
  local state, now = wezterm.GLOBAL, os.time()
  local current, saved = session_snapshot(), session_read()
  if current == "" or current == saved then
    state.session_smaller = nil
    return
  end
  if session_size(current) < session_size(saved) then
    if state.session_smaller ~= current then
      state.session_smaller = current
      state.session_since = now
    end
    if now < state.session_since + session_interval or now < (state.session_started or 0) + 20 then
      return
    end
  end
  local file = io.open(session_file, "w")
  if file then
    file:write(current, "\n")
    file:close()
  end
  state.session_smaller = nil
end

-- Fires about once a second while the window is being redrawn.
-- The snapshot runs on the GUI thread and asks Windows for the folder of every pane that has
-- not reported one, so it is taken every few seconds only.
wezterm.on("update-status", function()
  local state, now = wezterm.GLOBAL, os.time()
  if state.session_paused or now < (state.session_checked or 0) + session_interval then
    return
  end
  state.session_checked = now
  session_save()
end)

local function session_restore()
  local file = io.open(session_file, "r")
  if not file then
    return
  end
  local window, active
  local function finish()
    if active then
      active:activate()
    end
    window, active = nil, nil
  end
  for line in file:lines() do
    local is_active, nvim, claude, folder = line:match("^tab (%d) (%d) (%d) (.+)$")
    if folder then
      local spawn = { cwd = folder }
      if nvim == "1" then
        local prefix = claude == "1" and "RESTORE_CLAUDE=1 " or ""
        -- spawn_tab ignores cwd when it is given a command, so the command changes folder.
        spawn.args = { bash, "-l", "-c", 'cd "$0" && ' .. prefix .. "nvim; exec bash", folder }
      end
      local ok, tab = pcall(function()
        if window then
          return (window:spawn_tab(spawn))
        end
        local first, _, new_window = wezterm.mux.spawn_window(spawn)
        window = new_window
        return first
      end)
      if not ok then
        wezterm.log_error("could not reopen " .. folder .. ": " .. tostring(tab))
      elseif is_active == "1" then
        active = tab
      end
    elseif line == "window" then
      finish()
    end
  end
  finish()
  file:close()
end

wezterm.on("gui-startup", function(cmd)
  if cmd and (cmd.args or cmd.cwd) then
    -- Started for one specific command or folder: leave the saved tabs alone.
    wezterm.GLOBAL.session_paused = true
    wezterm.mux.spawn_window(cmd)
    return
  end
  -- Neovim and Claude need a moment to come back before the tabs are saved again.
  wezterm.GLOBAL.session_started = os.time()
  session_restore()
end)

return config
