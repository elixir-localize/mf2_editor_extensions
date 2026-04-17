# helix-mf2

MessageFormat 2 support for the [Helix](https://helix-editor.com/) editor.

## Install

1. Append `languages.toml` to `~/.config/helix/languages.toml` (Helix merges with built-ins).

2. Copy `queries/highlights.scm` to `~/.config/helix/runtime/queries/mf2/highlights.scm`.

3. Copy `queries/injections.scm` to `~/.config/helix/runtime/queries/elixir/injections.scm` so that Elixir `~M` sigils switch to MF2 highlighting inside the sigil body.

4. Fetch and build the grammar:

   ```bash
   hx --grammar fetch
   hx --grammar build
   ```

5. Restart Helix. Open a `.mf2` file or an Elixir file with `~M` sigils — both should highlight correctly.

## What it provides

* Syntax highlighting for `.mf2` files (every token class mapped to a standard Helix capture).
* MF2 injection into Elixir `~M` / `~m` sigils — inside the sigil body, Helix switches to the MF2 grammar.

## Queries

The `highlights.scm` file uses standard tree-sitter capture names (`@variable`, `@function`, `@keyword.*`, `@string`, `@tag`, …), so any Helix theme renders MF2 correctly without per-theme customisation.
