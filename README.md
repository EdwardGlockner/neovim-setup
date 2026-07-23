# neovim-setup

A lightweight personal Neovim configuration focused on fast navigation, LSP support, fuzzy finding, Git tooling, and a simple Lua-based setup.

## Included

- `rose-pine` colorscheme
- `telescope.nvim` for file and text search
- `nvim-treesitter` for syntax highlighting
- `harpoon` for quick file navigation
- `vim-fugitive` for Git integration
- `undotree` for undo history
- `nvim-lint` for on-save linting
- `lsp-zero`, `mason`, and `nvim-cmp` for LSP and completion

## Structure

```text
.
├── init.lua
├── lua/edward/
│   ├── init.lua
│   ├── packer.lua
│   ├── remap.lua
│   └── set.lua
├── plugin/
│   ├── diagnostics.lua
│   └── lsp.lua
└── after/plugin/
    ├── fugitive.lua
    ├── harpoon.lua
    ├── lint.lua
    ├── telescope.lua
    ├── treesitter.lua
    └── undotree.lua
```

## Install

Clone this repository into your Neovim config directory.

Linux / macOS:

```bash
git clone https://github.com/EdwardGlockner/neovim-setup.git ~/.config/nvim
```

Windows:

```powershell
git clone https://github.com/EdwardGlockner/neovim-setup.git $env:LOCALAPPDATA\\nvim
```

Open Neovim once to let `packer.nvim` bootstrap automatically.

## Post Install

Run `:PackerSync` if plugins are not installed automatically.

Run `:Mason` to install the language servers and tools you want to use.

## Notes

- Undo files are stored in Neovim's standard state directory.
- The config is written for personal use, so keymaps and plugins are intentionally opinionated.
