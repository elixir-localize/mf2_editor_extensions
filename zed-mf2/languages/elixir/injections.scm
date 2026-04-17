; Inject the MF2 grammar into Elixir `~M` sigils so that their contents
; are parsed and syntax-highlighted as MessageFormat 2 messages.
;
; Both `~M"..."` (no interpolation, compile-time canonicalisation) and
; `~m"..."` (interpolation allowed) are injected. Same grammar applies.
;
; This file is read by Zed when editing Elixir files; combined with the
; Elixir extension's own injections, it teaches the editor to switch
; grammar inside the sigil body.

((sigil
  (sigil_name) @_name
  (quoted_content) @injection.content)
 (#any-of? @_name "M" "m")
 (#set! injection.language "mf2"))
