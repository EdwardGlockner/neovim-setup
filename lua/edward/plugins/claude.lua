-- npm installs "claude" (a shell script) next to "claude.cmd"; Windows can only start the latter.
local terminal_cmd = nil
if vim.fn.has("win32") == 1 and vim.fn.executable("claude.cmd") == 1 then
  terminal_cmd = "claude.cmd"
end

return {
  "coder/claudecode.nvim",
  lazy = false,
  opts = {
    terminal_cmd = terminal_cmd,
    terminal = { provider = "native" },
  },
  keys = {
    { "<leader>cc", "<cmd>ClaudeCode<cr>" },
    { "<leader>cf", "<cmd>ClaudeCodeFocus<cr>" },
    { "<leader>cr", "<cmd>ClaudeCode --resume<cr>" },
    { "<leader>cb", "<cmd>ClaudeCodeAdd %<cr>" },
    { "<leader>cs", "<cmd>ClaudeCodeSend<cr>", mode = "v" },
    { "<leader>ca", "<cmd>ClaudeCodeDiffAccept<cr>" },
    { "<leader>cd", "<cmd>ClaudeCodeDiffDeny<cr>" },
  },
}
