# tree-sitter-mf2

A [tree-sitter](https://tree-sitter.github.io/) grammar for ICU [MessageFormat 2.0](https://unicode.org/reports/tr35/tr35-messageFormat.html) (MF2) messages.

Intended as the basis for:

* Editor syntax highlighting (nvim-treesitter, Helix, Zed, Neovide, …) — drop-in capture names match the Localize MF2 Pygments taxonomy so a single colour scheme covers both editor highlighting and `Localize.Message.to_html/2` output.

* An LSP server for MF2 (hover, goto, rename, diagnostics, semantic tokens, selection ranges). Tree-sitter's incremental reparse and built-in error recovery make it far better suited to LSP use than the pure-Elixir NimbleParsec parser that ships inside the Localize hex package.

* Any other tooling that needs a resilient, position-aware CST for MF2.

This folder is **not shipped in the Localize hex package**. It lives alongside the library as a sibling artefact; publish it separately (e.g. as `tree-sitter-mf2` on npm) or vendor it into an editor plugin.

## Layout

```
tree-sitter-mf2/
├── grammar.js              # Grammar definition.
├── package.json            # npm metadata + tree-sitter CLI deps.
├── queries/
│   ├── highlights.scm      # Editor syntax-highlight captures.
│   └── injections.scm      # Host-language injection hints.
└── test/
    └── corpus/             # Canonical tree-sitter test fixtures.
        ├── simple.txt
        ├── markup.txt
        └── complex.txt
```

## Building

Requires Node.js and the tree-sitter CLI.

```bash
cd tree-sitter-mf2
npm install                 # installs tree-sitter-cli
npx tree-sitter generate    # produces src/parser.c
npx tree-sitter test        # runs the corpus in test/
npx tree-sitter parse examples/hello.mf2
```

After `generate`, the resulting `src/parser.c` can be compiled into:

* An ABI-compatible shared library for editors (`tree-sitter build`).
* A WASM bundle for browser / Node playgrounds (`tree-sitter build --wasm`).
* An Elixir NIF via [`tree_sitter`](https://hex.pm/packages/tree_sitter).

## Grammar summary

Two top-level message forms — matching the MF2 spec:

* **`simple_message`** — a pattern of text, escapes, and placeholders (expressions or markup). Starts with anything except `.` (per the spec — a leading `.` triggers complex_message).

* **`complex_message`** — zero or more declarations (`.input`, `.local`), then either a `quoted_pattern` (`{{ … }}`) or a `matcher` (`.match` + variants).

Key terminal nodes (aliases):

* `keyword_input`, `keyword_local`, `keyword_match` — reserved declaration keywords.
* `catchall` — the `*` variant key.
* `self_closing` — the `/` in standalone markup (`{#br /}`).
* `namespace` — the prefix in `ns:func` identifiers.

Whitespace is significant in patterns (text), and insignificant inside expression braces `{ … }`. The grammar sets `extras: []` and handles whitespace (`_s`) explicitly at every permitted point, so no ambient whitespace is eaten where it mattered.

## Why tree-sitter rather than extending the NimbleParsec parser?

The Localize hex package already includes a NimbleParsec parser that produces a clean AST for runtime formatting. That parser is a PEG (backtracking) parser and is not well-suited to the LSP use case because:

1. It fails at the first parse error with no recovery — an LSP over it would squiggle one location and become useless.
2. The AST is abstract (whitespace and punctuation collapsed) — hover ranges, selection ranges, and folding need a CST that covers every byte.
3. It is not incremental — a full reparse per keystroke is wasteful.

Tree-sitter addresses all three natively: error recovery via GLR, a lossless CST, and incremental parsing. The two parsers coexist: NimbleParsec for the runtime (fast, strict, fails cleanly on bad input), tree-sitter for tooling (resilient, position-aware, editor-friendly).

## Test corpus

Run `npx tree-sitter test` after `generate`. Each `.txt` file in `test/corpus/` contains one or more test cases with the canonical tree-sitter format — name, source, expected S-expression tree — separated by `---`.

## Highlight capture names

The `queries/highlights.scm` file uses standard tree-sitter capture names (`@variable`, `@function`, `@keyword`, `@string`, `@tag`, …) so the grammar is drop-in compatible with nvim-treesitter, Helix, and Zed. Mapping table:

| MF2 node                 | Capture                   |
| ------------------------ | ------------------------- |
| `variable.name`          | `@variable`               |
| `function.identifier`    | `@function`               |
| markup tag identifier    | `@tag`                    |
| `option.identifier`      | `@property`               |
| `attribute.identifier`   | `@attribute`              |
| `quoted_literal`         | `@string`                 |
| `number_literal`         | `@number`                 |
| `escape` / `quoted_escape` | `@string.escape`        |
| `text`                   | `@string`                 |
| `keyword_input/local/match` | `@keyword.*`           |
| `catchall`               | `@constant.builtin`       |

## Status

Grammar is complete for valid MF2 inputs (simple and complex messages, declarations, markup, literals, attributes, options). Not yet implemented: `reserved-statement` and `reserved-annotation` productions from the spec (rarely used in practice — placeholder for future extension), and the full Unicode name-start range (the current approximation covers all Basic Multilingual Plane letters plus common Unicode connectors).

Error recovery is inherited from tree-sitter's GLR engine — invalid input produces a CST with `ERROR` and `MISSING` nodes at the failure points rather than aborting.

## Licence

Apache-2.0. See the Localize root `LICENSE` file.
