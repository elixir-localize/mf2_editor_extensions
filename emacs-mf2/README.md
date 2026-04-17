# emacs-mf2

MessageFormat 2 tree-sitter major mode for Emacs 29+.

## What it provides

* **`mf2-ts-mode`** — a tree-sitter-powered major mode for `.mf2` files. Font-lock rules cover every MF2 token class mapped to standard Emacs font-lock faces (`font-lock-keyword-face`, `font-lock-variable-name-face`, `font-lock-function-name-face`, `font-lock-function-call-face` for markup tags, `font-lock-preprocessor-face` for attributes, `font-lock-string-face`, `font-lock-number-face`, `font-lock-escape-face`, `font-lock-bracket-face`, `font-lock-delimiter-face`). Any Emacs theme renders it without custom work.

* **Elixir `~M` sigil injection** — call `mf2-ts-enable-elixir-injection` from your `elixir-ts-mode-hook` and the MF2 grammar is layered into Elixir buffers. The sigil body of every `~M"..."`, `~M"""..."""`, `~M(...)`, and lowercase `~m` sigil is reparsed as MF2 via Emacs' `treesit-range-settings`. Outside the sigil the file remains Elixir.

## Requirements

* Emacs **29.1 or newer**, built with tree-sitter support. Check via `M-: (treesit-available-p) RET` — should return `t`.
* The `tree-sitter-mf2` grammar installed through Emacs' built-in language grammar installer.
* For sigil injection: `elixir-ts-mode` active (built-in since Emacs 29.2) and its grammar installed.

## Install

### 1. Install the MF2 grammar

Add to your init file:

```elisp
(require 'treesit)

(add-to-list 'treesit-language-source-alist
             '(mf2 "https://github.com/<you>/mf2_editor_extensions"
                   :source-dir "tree-sitter-mf2"))
```

Then run `M-x treesit-install-language-grammar RET mf2 RET`. Emacs clones the repo, runs `tree-sitter generate` in `tree-sitter-mf2/`, and compiles the parser into `~/.emacs.d/tree-sitter/`.

### 2. Install the mode

Drop `mf2-ts-mode.el` somewhere on your `load-path` and `(require 'mf2-ts-mode)` — or with use-package:

```elisp
(use-package mf2-ts-mode
  :load-path "~/.emacs.d/lisp/mf2-editor-extensions/emacs-mf2"
  :mode "\\.mf2\\'")
```

### 3. (Optional) Enable Elixir sigil injection

```elisp
(use-package mf2-ts-mode
  ;; …previous config…
  :hook (elixir-ts-mode . mf2-ts-enable-elixir-injection))
```

Or explicitly:

```elisp
(add-hook 'elixir-ts-mode-hook #'mf2-ts-enable-elixir-injection)
```

Reopen any Elixir buffer and `~M` sigil contents will be highlighted as MF2.

## How the injection works

Emacs' treesit supports *multi-language parsing* via `treesit-range-settings`. Our range rule:

```elisp
(treesit-range-rules
 :embed 'mf2
 :host 'elixir
 '((sigil (sigil_name) @_name
          (quoted_content) @mf2)
   (:match "\\`[Mm]\\'" @_name)))
```

tells treesit: *while parsing an Elixir buffer, also run the MF2 parser on every `quoted_content` region whose surrounding `sigil` has name `M` or `m`.* Emacs then applies MF2 font-lock rules inside those ranges and Elixir font-lock rules outside them. The two parse trees coexist on the same buffer.

## Not included

* An LSP client. MF2 is a small language and doesn't yet have a language server. When one exists (see the Localize repository's planning notes), it will sit on top of `tree-sitter-mf2` and integrate via `lsp-mode` or `eglot` like any other tree-sitter-LSP pair.

* Indentation rules. MF2 has minimal nesting (quoted patterns, expressions, markup) and no canonical "format". This mode does not reformat; it only highlights. `mix format` on the Elixir side will canonicalise `~M` sigil contents via `Localize.Message.canonical_message/2` if you opt in.

## Licence

Apache-2.0.
