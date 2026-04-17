# zed-mf2

A Zed editor extension that adds syntax highlighting for ICU MessageFormat 2 (MF2) messages, both as standalone `.mf2` files and inside Elixir `~M` sigils.

## What it does

* **Standalone `.mf2` files** — recognised as MF2; the tree-sitter-mf2 grammar parses them; `highlights.scm` colours variables, functions, markup tags, literals, etc.

* **Elixir `~M` sigils** — Zed parses the Elixir source with its built-in Elixir grammar, then injects the MF2 grammar into the body of every `~M"..."` / `~M"""..."""` / `~m"..."` sigil. Inside the sigil, you get MF2 highlighting and tree-sitter-level syntax awareness (selection ranges, structural navigation, folding). Outside, the Elixir code is highlighted as usual.

## Layout

```
zed-mf2/
├── extension.toml                       # extension metadata + grammar ref.
├── grammars/                            # (reserved for precompiled grammars).
└── languages/
    ├── mf2/
    │   ├── config.toml                  # file-type association, brackets.
    │   ├── highlights.scm               # MF2 → capture-name mapping.
    │   └── injections.scm               # (no sub-injections in MF2 itself.)
    └── elixir/
        └── injections.scm               # ~M sigils → mf2.
```

The `extension.toml` points Zed at the `tree-sitter-mf2/` folder in this repository for the grammar source. Zed builds it on install.

## Install (local / development)

From Zed: `zed: install dev extension` → pick this `zed-mf2` folder.

Zed clones the grammar repo (this Localize monorepo), runs `tree-sitter generate` in `tree-sitter-mf2/`, compiles the parser, and registers the language. On subsequent Elixir files, `~M` sigils start highlighting as MF2 immediately.

## Install (published)

When published to Zed's extension registry, users run `zed: extensions` → search "MessageFormat 2" → install. Zed downloads this extension and the referenced grammar.

## How the injection works

The key file is `languages/elixir/injections.scm`:

```scheme
((sigil
  (sigil_name) @_name
  (quoted_content) @injection.content)
 (#any-of? @_name "M" "m")
 (#set! injection.language "mf2"))
```

Zed reads this when editing Elixir. When the Elixir grammar matches a `sigil` node whose name is `M` or `m`, the body (`quoted_content`) is reparsed with the MF2 grammar. Captures inside the MF2 parse contribute to highlighting independently.

## Capture names

See `languages/mf2/highlights.scm`. The captures follow standard tree-sitter conventions (`@variable`, `@function`, `@tag`, `@keyword`, `@string`, `@string.escape`, `@number`, `@punctuation.bracket`, `@punctuation.special`, `@property`, `@attribute`, `@constant.builtin`). Any Zed theme picks them up automatically — no theme work is needed.

## Tree-sitter grammar

The grammar source lives at the repository root in [`tree-sitter-mf2/`](../tree-sitter-mf2/). That folder is the source of truth; this Zed extension is a thin packaging layer on top of it.

## Not shipped with Localize

This folder is reference / distribution material for the editor extension. It is **not part of the Localize Elixir package** on hex.pm — the hex tarball's whitelist excludes it automatically. Publish to Zed's extension registry separately when ready.
