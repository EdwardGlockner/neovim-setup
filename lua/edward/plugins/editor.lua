return {
  {
    "rose-pine/neovim",
    name = "rose-pine",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("rose-pine")
    end,
  },

  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("telescope").setup({
        defaults = {
          mappings = {
            i = {
              ["<Tab>"] = "move_selection_next",
              ["<S-Tab>"] = "move_selection_previous",
            },
          },
        },
      })

      local builtin = require("telescope.builtin")
      vim.keymap.set("n", "<leader>pf", builtin.find_files)
      vim.keymap.set("n", "<C-p>", builtin.git_files)
      vim.keymap.set("n", "<leader>ps", function()
        builtin.grep_string({ search = vim.fn.input("Grep > ") })
      end)
      vim.keymap.set("n", "<leader>pg", builtin.live_grep)
      vim.keymap.set("n", "<leader>dd", builtin.diagnostics)
    end,
  },

  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local harpoon = require("harpoon")
      harpoon:setup()

      vim.keymap.set("n", "<leader>a", function() harpoon:list():add() end)
      vim.keymap.set("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)

      for i, key in ipairs({ "<C-h>", "<C-t>", "<C-n>", "<C-s>" }) do
        vim.keymap.set("n", key, function() harpoon:list():select(i) end)
      end
    end,
  },

  {
    "mbbill/undotree",
    config = function()
      vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle)
    end,
  },

  { "nvim-focus/focus.nvim", opts = {} },

  {
    "stevearc/oil.nvim",
    lazy = false,
    opts = {},
    keys = {
      { "<leader>pv", "<cmd>Oil<cr>" },
      { "-", "<cmd>Oil<cr>" },
    },
  },

  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
}
