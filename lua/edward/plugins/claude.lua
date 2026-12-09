local wez = require("edward.wezterm")

-- npm installs "claude" (a shell script) next to "claude.cmd"; Windows can only start the latter.
local terminal_cmd = nil
if vim.fn.has("win32") == 1 and vim.fn.executable("claude.cmd") == 1 then
  terminal_cmd = "claude.cmd"
end

local keys = {
  { "<leader>cb", "<cmd>ClaudeCodeAdd %<cr>" },
  { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "v" },
  { "<leader>ca", "<cmd>ClaudeCodeDiffAccept<cr>" },
  { "<leader>cd", "<cmd>ClaudeCodeDiffDeny<cr>" },
}

if wez.available then
  -- Claude runs in a WezTerm pane to the right: Neovim's terminal does not pass the mouse
  -- wheel through, so Claude could not scroll its own history there.
  local pane

  local function alive()
    local out = pane and wez.cli({ "list", "--format", "json" })
    if not out then
      return false
    end
    for _, p in ipairs(vim.json.decode(out)) do
      if tostring(p.pane_id) == pane then
        return true
      end
    end
    return false
  end

  -- .wezterm.lua recognises Claude panes by this user variable ("claude" in base64).
  local mark = [[printf '\033]1337;SetUserVar=role=Y2xhdWRl\007'; ]]

  -- The pane reports its folder (OSC 7) so WezTerm does not look it up from the process list.
  local function cwd_mark()
    return [[printf '\033]7;%s\033\\' ']] .. wez.cwd_url() .. [['; ]]
  end

  -- Names the session after the folder, like the tab, so it can be told apart on the phone.
  local function claude()
    local name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t"):gsub("'", [['\'']])
    return "claude --remote-control '" .. name .. "'"
  end

  local function open(command, quiet)
    if alive() then
      wez.cli({ "activate-pane", "--pane-id", pane })
      return
    end
    -- Claude turns its full-screen mode, and the scroll keys with it, off for good after two
    -- starts that were killed early, which closing the window can do. NO_FLICKER keeps it on.
    local env = "ENABLE_IDE_INTEGRATION=true FORCE_CODE_TERMINAL=true CLAUDE_CODE_NO_FLICKER=1"
    local port = require("claudecode").state.port
    if port then
      env = env .. " CLAUDE_CODE_SSE_PORT=" .. port
    end
    local shell = vim.o.shell:gsub('"', "")
    local out = wez.cli({
      "split-pane", "--right", "--percent", "45", "--cwd", vim.fn.getcwd(),
      "--", shell, "-c", mark .. cwd_mark() .. "export " .. env .. "; " .. (command or "exec " .. claude()),
    })
    pane = out and vim.trim(out) or nil
    if not pane and not quiet then
      vim.notify("Could not open a WezTerm pane for Claude", vim.log.levels.ERROR)
    end
  end

  vim.list_extend(keys, {
    { "<leader>cc", function() open() end },
    { "<leader>cf", function() open() end },
    { "<leader>cr", function() open("exec claude --resume") end },
  })

  -- Set by .wezterm.lua when it reopens a tab that had a Claude pane.
  if vim.env.RESTORE_CLAUDE then
    vim.env.RESTORE_CLAUDE = nil
    -- WezTerm can be slow to answer while every tab is starting, so this tries a few times.
    local function restore(tries)
      -- --continue fails in a folder without conversations.
      open(claude() .. " --continue || exec " .. claude(), tries > 1)
      if pane then
        wez.cli({ "activate-pane-direction", "Left" })
      elseif tries > 1 then
        vim.defer_fn(function() restore(tries - 1) end, 2000)
      end
    end
    vim.api.nvim_create_autocmd("VimEnter", {
      callback = function()
        vim.schedule(function() restore(5) end)
      end,
    })
  end

  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      if alive() then
        wez.cli({ "kill-pane", "--pane-id", pane })
      end
    end,
  })
else
  vim.list_extend(keys, {
    { "<leader>cc", "<cmd>ClaudeCode<cr>" },
    { "<leader>cf", "<cmd>ClaudeCodeFocus<cr>" },
    { "<leader>cr", "<cmd>ClaudeCode --resume<cr>" },
  })
end

return {
  "coder/claudecode.nvim",
  lazy = false,
  opts = {
    terminal_cmd = terminal_cmd,
    terminal = { provider = wez.available and "none" or "native" },
  },
  keys = keys,
}
