-- A start that ends on an empty unnamed buffer shows the directory instead.
local function explorer_if_empty()
  vim.schedule(function()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local empty = #lines == 1 and lines[1] == ""
    if vim.fn.argc() == 0 and vim.api.nvim_buf_get_name(0) == "" and vim.bo.buftype == "" and empty then
      require("oil").open()
    end
  end)
end

-- Closing the WezTerm window kills Neovim before auto-session can save, so inside WezTerm the
-- session is also saved while working, and Neovim quits when its WezTerm is gone.
local function save_while_working()
  local pid = tonumber((vim.env.WEZTERM_UNIX_SOCKET or ""):match("gui%-sock%-(%d+)$"))
  if not pid then
    return
  end

  local changed = false
  vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "WinNew", "WinClosed", "CursorHold" }, {
    callback = function() changed = true end,
  })

  -- Saving closes popups and tool windows, so it waits until only files are on screen.
  local function only_files()
    local named = false
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.api.nvim_win_get_config(win).relative ~= "" then
        return false
      end
      if vim.bo[buf].buftype ~= "" and vim.bo[buf].filetype ~= "oil" then
        return false
      end
      named = named or vim.api.nvim_buf_get_name(buf) ~= ""
    end
    return named and vim.api.nvim_get_mode().mode == "n"
  end

  vim.uv.new_timer():start(2000, 2000, vim.schedule_wrap(function()
    if not vim.uv.kill(pid, 0) then
      -- Refuses to quit when there are unsaved edits.
      pcall(vim.cmd, "noautocmd qa")
    elseif changed and only_files() then
      changed = false
      pcall(require("auto-session").auto_save_session)
    end
  end))
end

return {
  "rmagatti/auto-session",
  lazy = false,
  init = function()
    -- Terminal buffers are left out: they would come back as empty shells.
    vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,localoptions"
  end,
  opts = {
    suppressed_dirs = { "~/", "~/Downloads", "/" },
    no_restore_cmds = { explorer_if_empty },
    post_restore_cmds = { explorer_if_empty },
  },
  config = function(_, opts)
    require("auto-session").setup(opts)
    save_while_working()
  end,
  keys = {
    { "<leader>pp", "<cmd>AutoSession search<cr>" },
  },
}
