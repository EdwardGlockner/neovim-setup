# neovim-setup

Personal Neovim config: fuzzy finding, LSP, Treesitter, Git, per-project sessions and Claude Code in a split. Works on Linux, macOS and Windows (where the shell is set to Git Bash).

## Requirements

- Neovim 0.12 or later
- git
- [ripgrep](https://github.com/BurntSushi/ripgrep) for text search
- [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) 0.26.1 or later and a C compiler, to build parsers
- Node.js for pyright
- [Claude Code](https://claude.com/claude-code) for the Claude keymaps

On Windows:

```bash
winget install Neovim.Neovim BurntSushi.ripgrep.MSVC tree-sitter.tree-sitter-cli BrechtSanders.WinLibs.POSIX.UCRT
```

## Install

```bash
git clone https://github.com/EdwardGlockner/neovim-setup.git ~/.config/nvim              # Linux, macOS
git clone https://github.com/EdwardGlockner/neovim-setup.git "$LOCALAPPDATA/nvim"        # Windows, Git Bash
```

Start `nvim`. lazy.nvim installs the plugins, Mason installs pyright and Treesitter builds its parsers on the first start. `lazy-lock.json` pins the plugin versions; `:Lazy update` moves them.

`wezterm.lua` is the matching [WezTerm](https://wezterm.org) config: copy it to `~/.wezterm.lua`, change the paths at the top and list your projects in `~/.wezterm-projects.lua`. It opens projects as tabs and reopens them, with their Claude panes, after a restart. Claude starts there with Remote Control on, named after the project folder.

## Plugins

| Plugin | Purpose |
|---|---|
| lazy.nvim | plugin manager |
| rose-pine | colorscheme |
| telescope.nvim | file and text search |
| harpoon (harpoon2) | jump between a few marked files |
| nvim-treesitter (main) | parsers for syntax highlighting |
| mason, mason-lspconfig, nvim-lspconfig | language servers |
| nvim-cmp, LuaSnip | completion and snippets |
| nvim-lint | ruff on save, when ruff is installed |
| vim-fugitive | Git |
| gitsigns.nvim | changed lines in the gutter, hunk staging |
| diffview.nvim | side-by-side diff of all changed files |
| oil.nvim | file explorer as an editable buffer |
| conform.nvim | format on save with the formatters that are installed |
| which-key.nvim | popup of the available keymaps |
| undotree | undo history |
| focus.nvim | split resizing |
| auto-session | one saved session per directory |
| claudecode.nvim | Claude Code terminal, selection sharing and diff review |

## Keymaps

Leader is space.

| Keys | Action |
|---|---|
| `<leader>pv`, `-` | file explorer (oil) |
| `<leader>pf` / `<C-p>` | find files / Git files |
| `<leader>ps` / `<leader>pg` | grep for a string / live grep |
| `<leader>pp` | pick a saved session (project) |
| `<leader>a`, `<C-e>` | harpoon: add file, menu |
| `<C-h>` `<C-t>` `<C-n>` `<C-s>` | harpoon files 1 to 4 |
| `<leader>gs` | Git status |
| `]c` / `[c` | next / previous changed hunk |
| `<leader>gp` `<leader>ga` `<leader>gr` `<leader>gb` | hunk: preview, stage, reset; blame line |
| `<leader>gd` / `<leader>gq` | open / close the diff view |
| `<leader>gl` | history of the current file |
| `<leader>u` | undotree |
| `<leader>v` / `<leader>h` | vertical / horizontal split |
| `<leader>t` `<leader>e` `<leader>m` | focus: toggle, equalise, maximise |
| `K` `gd` `gD` `gi` `go` `gr` `gs` | LSP hover, definition, declaration, implementation, type, references, signature |
| `<F2>` / `<F4>` / `<leader>f` | rename / code action / format |
| `gl`, `<leader>do` | diagnostic under the cursor |
| `<leader>d[` / `<leader>d]` | previous / next diagnostic |
| `<leader>dd` | all diagnostics |
| `<leader>cc` / `<leader>cf` | toggle / focus Claude |
| `<leader>cr` | resume a Claude conversation |
| `<leader>cb` | add the current file to Claude's context |
| `<leader>cs` (visual) | send the selection to Claude |
| `<leader>ca` / `<leader>cd` | accept / reject Claude's diff |
| `<leader>y`, `<leader>Y` | yank to the system clipboard |
| `<leader>s` | replace the word under the cursor |

## Layout

```text
init.lua
wezterm.lua       WezTerm config, copied to ~/.wezterm.lua
lua/edward/
  init.lua
  remap.lua       keymaps that need no plugin
  set.lua         options
  shell.lua       Git Bash as the shell on Windows
  lazy.lua        plugin manager bootstrap
  plugins/        one file per plugin group
```
