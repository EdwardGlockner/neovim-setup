return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  keys = {
    { "<leader>f", function() require("conform").format({ lsp_format = "fallback" }) end },
  },
  opts = {
    -- Formatters that are not installed are skipped.
    formatters_by_ft = {
      python = { "ruff_format" },
      rust = { "rustfmt" },
      lua = { "stylua" },
      javascript = { "prettier" },
      typescript = { "prettier" },
      json = { "prettier" },
      yaml = { "prettier" },
    },
    format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
  },
}
