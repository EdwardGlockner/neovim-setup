-- Helpers for running inside WezTerm: Claude lives in a WezTerm pane beside Neovim.
local M = {}

local exe = vim.fn.exepath("wezterm")
if exe == "" and vim.fn.executable("C:/Program Files/WezTerm/wezterm.exe") == 1 then
    exe = "C:/Program Files/WezTerm/wezterm.exe"
end

M.available = vim.env.WEZTERM_PANE ~= nil and exe ~= ""

if M.available then
    -- .wezterm.lua recognises the Neovim pane by this title.
    vim.o.title = true
    vim.o.titlestring = "nvim"
end

function M.cli(args)
    local cmd = { exe, "cli" }
    vim.list_extend(cmd, args)
    local ok, res = pcall(function()
        return vim.system(cmd, { text = true }):wait(3000)
    end)
    if not ok or res.code ~= 0 then
        return nil
    end
    return res.stdout
end

local directions = { h = "Left", j = "Down", k = "Up", l = "Right" }

-- Moves to the next Neovim window, or to the next WezTerm pane at the edge.
function M.move(key)
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(key)
    if M.available and vim.api.nvim_get_current_win() == win then
        M.cli({ "activate-pane-direction", directions[key] })
    end
end

return M
