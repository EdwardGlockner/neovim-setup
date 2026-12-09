
vim.g.mapleader = " "
-- Handles splitting
vim.keymap.set("n", "<leader>v", vim.cmd.vsp)
vim.keymap.set("n", "<leader>h", vim.cmd.sp)
vim.keymap.set("n", "<leader>t", vim.cmd.FocusToggle)
vim.keymap.set("n", "<leader>e", vim.cmd.FocusEqualise)
vim.keymap.set("n", "<leader>m", vim.cmd.FocusMaximise)

-- Alt+h/j/k/l moves between windows, also out of a terminal. In WezTerm the same keys
-- and Ctrl+w h/j/k/l continue into the neighbouring WezTerm pane.
local wez = require("edward.wezterm")
for _, key in ipairs({ "h", "j", "k", "l" }) do
    vim.keymap.set("n", "<M-" .. key .. ">", function() wez.move(key) end)
    vim.keymap.set("t", "<M-" .. key .. ">", "<cmd>wincmd " .. key .. "<CR>")
    if wez.available then
        vim.keymap.set("n", "<C-w>" .. key, function() wez.move(key) end)
        vim.keymap.set("n", "<C-w><C-" .. key .. ">", function() wez.move(key) end)
    end
end

-- Ctrl+w h/j/k/l out of a terminal, Ctrl+w n to normal mode. A two-key mapping is dropped when the terminal prints
-- between the keys, so the second key is read here. Ctrl+w is never passed to the terminal.
vim.keymap.set("t", "<C-w>", function()
    local key
    repeat
        -- With Ctrl still held the second key arrives as <C-H> and so on
        local name = vim.fn.keytrans(vim.fn.getcharstr())
        key = name:match("^<C%-(%a)>$") or name
    until #key == 1 or key == "<Esc>" -- skips pseudo-keys such as CursorHold
    key = key:lower()
    if key:match("^[hjkl]$") then
        vim.cmd.wincmd(key)
    elseif key == "n" then
        vim.cmd.stopinsert()
    end
end)

-- Ctrl+w n pressed again in a terminal buffer would run the built-in "new window"
vim.api.nvim_create_autocmd("TermOpen", {
    callback = function(ev)
        vim.keymap.set("n", "<C-w>n", "<Nop>", { buffer = ev.buf })
        vim.keymap.set("n", "<C-w><C-n>", "<Nop>", { buffer = ev.buf })
    end,
})

-- Moving into a terminal window starts typing in it
vim.api.nvim_create_autocmd("WinEnter", {
    callback = function()
        if vim.bo.buftype == "terminal" then
            vim.cmd.startinsert()
        end
    end,
})

-- Moving text around
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

vim.keymap.set("x", "<leader>p", "\"_dP")

vim.keymap.set("n", "<leader>y", "\"+y")
vim.keymap.set("v", "<leader>y", "\"+y")
vim.keymap.set("n", "<leader>Y", "\"+Y")

vim.keymap.set("n", "<leader>d", "\"_d")
vim.keymap.set("v", "<leader>d", "\"_d")

vim.keymap.set("i", "<C-c>", "<Esc>")

vim.keymap.set("n", "Q", "<nop>")
if vim.fn.has("win32") == 0 then
    vim.keymap.set("n", "<C-f>", "<cmd>silent !tmux neww tmux-sessionizer<CR>")
    vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })
end

vim.keymap.set("n", "<C-k>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<C-j>", "<cmd>cprev<CR>zz")
vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz")

--search and replace the word that you are on.
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])

