# vim-mf2

MessageFormat 2 syntax highlighting for classic Vim (not Neovim — for Neovim use [`../nvim-mf2`](../nvim-mf2) which uses tree-sitter and has richer highlighting + Elixir `~M` injection).

## Install

### Manual

```bash
mkdir -p ~/.vim/{syntax,ftdetect}
cp syntax/mf2.vim ~/.vim/syntax/mf2.vim
cp ftdetect/mf2.vim ~/.vim/ftdetect/mf2.vim
```

### vim-plug

```vim
Plug '<you>/mf2_editor_extensions', { 'rtp': 'vim-mf2' }
```

### packer.nvim / lazy.nvim

Use [`../nvim-mf2`](../nvim-mf2) instead — far better experience via tree-sitter.

## What it provides

* `.mf2` files are recognised and highlighted.
* Syntax classes: declarations (`.input`, `.local`, `.match`), variables (`$var`), functions (`:func`), attributes (`@attr`), options (`name=`), markup tags (`{#tag}`, `{/tag}`), quoted literals (`|...|`), numbers, escapes.

## Not provided

* **Elixir `~M` sigil injection.** Classic Vim's regex-based syntax engine can't cleanly hand off to another syntax inside a region. If you need MF2 highlighting inside Elixir sigils, use Neovim with `nvim-mf2` (tree-sitter handles the injection properly).

* **Error-tolerant parsing / LSP.** This is a colouring-only syntax file. For diagnostics and hover use the tree-sitter grammar in a supporting editor.
