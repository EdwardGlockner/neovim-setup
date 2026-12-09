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

    -- Tells WezTerm the folder (OSC 7). Without it WezTerm walks the process list for every
    -- tab title and session save, which freezes its window on a busy machine.
    function M.cwd_url()
        local path = vim.fn.getcwd():gsub("\\", "/"):gsub("^(%a:)", "/%1")
        return "file://" .. vim.uv.os_gethostname() .. vim.uri_encode(path):gsub("'", "%%27")
    end

    local function report_cwd()
        pcall(vim.api.nvim_ui_send, "\027]7;" .. M.cwd_url() .. "\027\\")
    end
    vim.api.nvim_create_autocmd({ "VimEnter", "DirChanged", "VimResume", "SessionLoadPost" }, {
        group = vim.api.nvim_create_augroup("EdwardWeztermCwd", { clear = true }),
        callback = report_cwd,
    })
    M.report_cwd = report_cwd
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
        -- Not waited for: starting wezterm.exe takes about half a second.
        pcall(vim.system, { exe, "cli", "activate-pane-direction", directions[key] })
    end
end

return M
