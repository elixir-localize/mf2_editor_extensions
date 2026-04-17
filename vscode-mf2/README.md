# vscode-mf2

MessageFormat 2 syntax highlighting for Visual Studio Code.

## What it provides

* `.mf2` files — full MF2 syntax highlighting via a TextMate grammar.
* Elixir source files — `~M"..."`, `~M"""..."""`, `~M(...)`, and the lowercase `~m` variants all switch to MF2 highlighting inside the sigil body via a grammar injection into `source.elixir`.
* Bracket matching, auto-closing pairs (`{{`/`}}`, `{`/`}`, `|`/`|`), and a sensible word pattern for navigation.

## Install

### Published (once released)

Marketplace → search "MessageFormat 2" → Install.

### Local (development)

```bash
cd vscode-mf2
npm install -g vsce
vsce package           # produces vscode-mf2-<version>.vsix
code --install-extension vscode-mf2-*.vsix
```

Or simply copy the folder to `~/.vscode/extensions/vscode-mf2-0.1.0/` and reload VS Code.

## Notes on implementation

Unlike the `tree-sitter-mf2` / `zed-mf2` / `nvim-mf2` / `helix-mf2` variants, VS Code uses **TextMate regex-based grammars**, not tree-sitter. The grammar under `syntaxes/` is a hand-written TextMate grammar covering the same token classes as the tree-sitter grammar. A future iteration could use VS Code's experimental tree-sitter path, but TextMate is the currently supported route.

The injection file (`mf2-elixir-injection.tmLanguage.json`) is what makes `~M` sigils inside Elixir files highlight as MF2 — VS Code matches its `injectionSelector: L:source.elixir` against the Elixir scope and splices the MF2 grammar into any matching sigil.

## Capture-name scheme

Standard TextMate scopes so themes pick them up:

| MF2 element | TextMate scope |
| ----------- | -------------- |
| `.input`, `.local`, `.match` | `keyword.control.*.mf2` |
| `$variable` | `variable.other.mf2` |
| `:function` | `entity.name.function.mf2` |
| `#tag` / `/tag` | `entity.name.tag.mf2` |
| `@attribute` | `storage.modifier.attribute.mf2` |
| `option=value` (option name) | `variable.parameter.option.mf2` |
| `|quoted literal|` | `string.quoted.other.mf2` |
| numbers | `constant.numeric.mf2` |
| escapes (`\{` etc.) | `constant.character.escape.mf2` |
| pattern text | `string.unquoted.text.mf2` |
