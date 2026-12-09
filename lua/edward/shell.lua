-- On Windows, run :terminal and :! through Git Bash instead of cmd.exe.
if vim.fn.has("win32") == 0 then
  return
end

-- bash.exe on PATH can be the WSL launcher in System32, so find the one next to git.
local git = vim.fn.exepath("git")
if git == "" then
  return
end

for dir in vim.fs.parents(vim.fs.normalize(git)) do
  local bash = dir .. "/bin/bash.exe"
  if vim.uv.fs_stat(bash) then
    vim.o.shell = '"' .. bash .. '"'
    vim.o.shellcmdflag = "-c"
    vim.o.shellquote = ""
    vim.o.shellxquote = ""
    vim.o.shellpipe = "2>&1| tee"
    vim.o.shellredir = ">%s 2>&1"
    return
  end
end
