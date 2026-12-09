return {
  "rmagatti/auto-session",
  lazy = false,
  init = function()
    -- Terminal buffers are left out: they would come back as empty shells.
    vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,localoptions"
  end,
  opts = {
    suppressed_dirs = { "~/", "~/Downloads", "/" },
  },
  keys = {
    { "<leader>pp", "<cmd>AutoSession search<cr>" },
  },
}
