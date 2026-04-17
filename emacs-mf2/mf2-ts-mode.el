;;; mf2-ts-mode.el --- Tree-sitter major mode for MessageFormat 2 -*- lexical-binding: t; -*-

;; Copyright (C) Localize contributors.
;; SPDX-License-Identifier: Apache-2.0

;; Author: Localize contributors
;; Keywords: languages, i18n, l10n, mf2, messageformat
;; Package-Requires: ((emacs "29.1"))
;; URL: https://github.com/<you>/mf2_editor_extensions
;; Version: 0.1.0

;;; Commentary:

;; A tree-sitter-powered major mode for ICU MessageFormat 2 (MF2)
;; messages.  Requires Emacs 29 or newer (built-in `treesit` support)
;; and the `tree-sitter-mf2' grammar.
;;
;; Features:
;;
;;   * Syntax highlighting for `.mf2' files.
;;
;;   * Optional injection of the MF2 grammar into Elixir `~M' / `~m'
;;     sigils, activated by calling `mf2-ts-enable-elixir-injection'
;;     (typically in your `elixir-ts-mode-hook').
;;
;; Installation:
;;
;;   1. Ensure Emacs was built with tree-sitter support:
;;      M-: (treesit-available-p) RET  => t
;;
;;   2. Install the grammar.  Add an entry to
;;      `treesit-language-source-alist' pointing at the
;;      `tree-sitter-mf2' folder of the mf2_editor_extensions repo,
;;      then run M-x treesit-install-language-grammar RET mf2 RET.
;;
;;        (add-to-list 'treesit-language-source-alist
;;                     '(mf2 "https://github.com/<you>/mf2_editor_extensions"
;;                           :source-dir "tree-sitter-mf2"))
;;
;;   3. Load this file (either via `require' or `use-package').
;;
;;   4. (Optional) enable Elixir ~M sigil injection:
;;
;;        (add-hook 'elixir-ts-mode-hook #'mf2-ts-enable-elixir-injection)

;;; Code:

(require 'treesit)

(defvar mf2-ts-mode--font-lock-settings
  (treesit-font-lock-rules
   :language 'mf2
   :feature 'keyword
   '((keyword_input) @font-lock-keyword-face
     (keyword_local) @font-lock-keyword-face
     (keyword_match) @font-lock-keyword-face
     (catchall)      @font-lock-constant-face)

   :language 'mf2
   :feature 'variable
   '((variable (name) @font-lock-variable-name-face)
     "$" @font-lock-variable-name-face)

   :language 'mf2
   :feature 'function
   '((function (identifier (name) @font-lock-function-name-face))
     (function ":" @font-lock-punctuation-face))

   :language 'mf2
   :feature 'tag
   '((markup_open_or_standalone (identifier (name) @font-lock-function-call-face))
     (markup_close              (identifier (name) @font-lock-function-call-face))
     (self_closing) @font-lock-builtin-face)

   :language 'mf2
   :feature 'attribute
   '((attribute (identifier (name) @font-lock-preprocessor-face))
     "@" @font-lock-preprocessor-face)

   :language 'mf2
   :feature 'option
   '((option (identifier (name) @font-lock-property-name-face)))

   :language 'mf2
   :feature 'string
   '((quoted_literal) @font-lock-string-face
     (quoted_char)    @font-lock-string-face
     (quoted_escape)  @font-lock-escape-face
     (unquoted_literal (name) @font-lock-string-face)
     (text)           @font-lock-string-face)

   :language 'mf2
   :feature 'number
   '((number_literal) @font-lock-number-face)

   :language 'mf2
   :feature 'escape
   '((escape) @font-lock-escape-face)

   :language 'mf2
   :feature 'bracket
   '(["{" "}" "{{" "}}" "|"] @font-lock-bracket-face)

   :language 'mf2
   :feature 'delimiter
   '(["=" "#" "/"] @font-lock-delimiter-face))
  "Font-lock rules for `mf2-ts-mode'.")

;;;###autoload
(define-derived-mode mf2-ts-mode prog-mode "MF2"
  "Major mode for editing ICU MessageFormat 2 messages, powered by tree-sitter."
  :group 'mf2
  (unless (treesit-ready-p 'mf2)
    (error
     "Tree-sitter for MF2 isn't ready.  Run \
M-x treesit-install-language-grammar RET mf2 RET"))

  (treesit-parser-create 'mf2)

  (setq-local treesit-font-lock-settings mf2-ts-mode--font-lock-settings)
  (setq-local treesit-font-lock-feature-list
              '((keyword string)
                (variable function tag attribute option)
                (number escape)
                (bracket delimiter)))

  (setq-local comment-start nil)
  (setq-local comment-end nil)

  (treesit-major-mode-setup))

;;;###autoload
(when (fboundp 'treesit-ready-p)
  (add-to-list 'auto-mode-alist '("\\.mf2\\'" . mf2-ts-mode)))

;; ──────────────────────────────────────────────────────────────────────
;; Elixir `~M' sigil injection.
;;
;; `treesit-range-settings' teaches treesit to create a second parser
;; (MF2) inside specific ranges of an Elixir-parsed buffer.  The range
;; predicate matches any Elixir `sigil' node whose name is `M' or `m',
;; and covers the `quoted_content' child.

(defvar mf2-ts-mode--elixir-range-rules
  (treesit-range-rules
   :embed 'mf2
   :host 'elixir
   '((sigil (sigil_name) @_name
            (quoted_content) @mf2)
     (:match "\\`[Mm]\\'" @_name))))

;;;###autoload
(defun mf2-ts-enable-elixir-injection ()
  "Enable MF2 syntax highlighting inside Elixir `~M' / `~m' sigils.
Add this function to `elixir-ts-mode-hook' to inject the MF2 grammar
into the current Elixir buffer:

  (add-hook \\='elixir-ts-mode-hook #\\='mf2-ts-enable-elixir-injection)"
  (interactive)
  (unless (derived-mode-p 'elixir-ts-mode)
    (user-error "Not in elixir-ts-mode"))
  (unless (treesit-ready-p 'mf2)
    (user-error
     "Tree-sitter for MF2 isn't ready.  Run \
M-x treesit-install-language-grammar RET mf2 RET"))

  ;; Create the secondary MF2 parser and register the range rule.
  (treesit-parser-create 'mf2)
  (setq-local treesit-range-settings
              (append (or treesit-range-settings '())
                      mf2-ts-mode--elixir-range-rules))

  ;; Merge MF2 font-lock settings into the existing Elixir ones so the
  ;; embedded ranges are coloured correctly.
  (setq-local treesit-font-lock-settings
              (append treesit-font-lock-settings
                      mf2-ts-mode--font-lock-settings))

  ;; Refresh fontification.
  (treesit-font-lock-recompute-features)
  (when (fboundp 'treesit-font-lock-fontify-region)
    (treesit-font-lock-fontify-region (point-min) (point-max))))

(provide 'mf2-ts-mode)

;;; mf2-ts-mode.el ends here
