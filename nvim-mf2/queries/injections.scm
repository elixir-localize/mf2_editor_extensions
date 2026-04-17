; Inject MF2 into Elixir `~M` / `~m` sigils. Place under
; `queries/elixir/injections.scm` in nvim-treesitter's query path.

((sigil
  (sigil_name) @_sigil_name
  (quoted_content) @injection.content)
 (#any-of? @_sigil_name "M" "m")
 (#set! injection.language "mf2"))
