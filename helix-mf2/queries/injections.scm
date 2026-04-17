; MF2 injection into Elixir `~M` / `~m` sigils. Place at
; `~/.config/helix/runtime/queries/elixir/injections.scm` (Helix merges
; user queries with the built-in ones).

((sigil
  (sigil_name) @_sigil_name
  (quoted_content) @injection.content)
 (#any-of? @_sigil_name "M" "m")
 (#set! injection.language "mf2"))
