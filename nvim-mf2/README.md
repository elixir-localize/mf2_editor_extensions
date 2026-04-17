# nvim-mf2

MessageFormat 2 support for Neovim via [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter).

## Install (local parser, manual registration)

Drop the queries in place and register the parser with nvim-treesitter. Minimal `init.lua`:

```lua
-- 1. Register the parser (clones + builds on first use).
local parser_config = require("nvim-treesitter.parsers").get_parser_configs()
parser_config.mf2 = {
  install_info = {
    url = "https://github.com/<you>/mf2_editor_extensions",
    files = { "tree-sitter-mf2/src/parser.c" },
    branch = "main",
    generate_requires_npm = false,
    requires_generate_from_grammar = true, -- run tree-sitter generate first
  },
  filetype = "mf2",
}

-- 2. Associate *.mf2 files with the filetype.
vim.filetype.add({ extension = { mf2 = "mf2" } })

-- 3. Run :TSInstall mf2 once, then enable highlight/injection modules.
require("nvim-treesitter.configs").setup({
  highlight = { enable = true },
  -- injections.scm below wires MF2 into Elixir ~M sigils automatically.
})
```

Copy `queries/highlights.scm` to `~/.config/nvim/queries/mf2/highlights.scm` and `queries/injections.scm` to `~/.config/nvim/queries/elixir/injections.scm`.

## What it does

* `.mf2` files are parsed and highlighted with the MF2 grammar.
* Elixir `~M"..."` and `~m"..."` sigils are reparsed inside as MF2 — nvim-treesitter switches grammars at the injection boundary.

## Queries

`queries/highlights.scm` uses standard nvim-treesitter capture names (`@variable`, `@function`, `@tag`, `@keyword.*`, `@string`, `@string.escape`, `@number`, `@punctuation.bracket`, `@punctuation.special`, `@property`, `@attribute`, `@constant.builtin`) so any Neovim colourscheme picks them up without custom highlight groups.

## Upstreaming

The long-term home for this is [nvim-treesitter/nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) itself. Once `tree-sitter-mf2` is published as its own repository, open a PR adding an entry to nvim-treesitter's parser registry and dropping these queries into `queries/mf2/`. The injection query goes in `queries/elixir/injections.scm` (appended to the existing file).
