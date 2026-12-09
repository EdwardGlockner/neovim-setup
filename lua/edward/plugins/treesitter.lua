return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    -- The Windows tree-sitter CLI calls cl.exe unless CC names another compiler.
    if vim.fn.has("win32") == 1 and not vim.env.CC and vim.fn.executable("cl") == 0 and vim.fn.executable("gcc") == 1 then
      vim.env.CC = "gcc"
    end

    require("nvim-treesitter").install({
      "bash",
      "cpp",
      "javascript",
      "json",
      "python",
      "rust",
      "toml",
      "typescript",
      "yaml",
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("EdwardTreesitter", { clear = true }),
      callback = function(ev)
        -- Fails for filetypes without an installed parser; those keep regex syntax.
        pcall(vim.treesitter.start, ev.buf)
      end,
    })
  end,
}
