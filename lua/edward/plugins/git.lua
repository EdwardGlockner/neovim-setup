return {
  {
    "tpope/vim-fugitive",
    config = function()
      vim.keymap.set("n", "<leader>gs", vim.cmd.Git)
    end,
  },

  {
    "lewis6991/gitsigns.nvim",
    opts = {
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(lhs, rhs)
          vim.keymap.set("n", lhs, rhs, { buffer = buf })
        end

        map("]c", function() gs.nav_hunk("next") end)
        map("[c", function() gs.nav_hunk("prev") end)
        map("<leader>gp", gs.preview_hunk)
        map("<leader>ga", gs.stage_hunk)
        map("<leader>gr", gs.reset_hunk)
        map("<leader>gb", gs.blame_line)
      end,
    },
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>" },
      { "<leader>gl", "<cmd>DiffviewFileHistory %<cr>" },
      { "<leader>gq", "<cmd>DiffviewClose<cr>" },
    },
  },
}
