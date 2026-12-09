return {
  {
    "mason-org/mason-lspconfig.nvim",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      vim.lsp.config("*", {
        capabilities = require("cmp_nvim_lsp").default_capabilities(),
      })

      -- Servers installed with :Mason are enabled automatically.
      require("mason-lspconfig").setup({
        ensure_installed = { "pyright" },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("EdwardLsp", { clear = true }),
        callback = function(ev)
          local function map(lhs, rhs)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf })
          end

          map("K", vim.lsp.buf.hover)
          map("gd", vim.lsp.buf.definition)
          map("gD", vim.lsp.buf.declaration)
          map("gi", vim.lsp.buf.implementation)
          map("go", vim.lsp.buf.type_definition)
          map("gr", vim.lsp.buf.references)
          map("gs", vim.lsp.buf.signature_help)
          map("<F2>", vim.lsp.buf.rename)
          map("<F4>", vim.lsp.buf.code_action)
        end,
      })

      vim.keymap.set("n", "gl", vim.diagnostic.open_float)
      vim.keymap.set("n", "<leader>do", vim.diagnostic.open_float)
      vim.keymap.set("n", "<leader>d[", function() vim.diagnostic.jump({ count = -1, float = true }) end)
      vim.keymap.set("n", "<leader>d]", function() vim.diagnostic.jump({ count = 1, float = true }) end)
    end,
  },

  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "saadparwaiz1/cmp_luasnip",
      "L3MON4D3/LuaSnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      local cmp = require("cmp")
      require("luasnip.loaders.from_vscode").lazy_load()

      cmp.setup({
        preselect = cmp.PreselectMode.None,
        completion = { completeopt = "menu,menuone,noinsert,noselect" },
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
          ["<C-Space>"] = cmp.mapping.complete(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "path" },
        }, {
          { name = "buffer" },
        }),
      })
    end,
  },

  {
    "mfussenegger/nvim-lint",
    config = function()
      local lint = require("lint")
      -- The defaults name linters that are usually not installed and error on save.
      lint.linters_by_ft = {
        python = vim.fn.executable("ruff") == 1 and { "ruff" } or {},
      }

      vim.api.nvim_create_autocmd("BufWritePost", {
        group = vim.api.nvim_create_augroup("EdwardLint", { clear = true }),
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
}
