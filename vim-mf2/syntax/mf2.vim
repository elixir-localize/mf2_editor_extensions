" Vim syntax file
" Language:     ICU MessageFormat 2 (MF2)
" Maintainer:   Localize contributors
" Filenames:    *.mf2
" Licence:      Apache-2.0

if exists("b:current_syntax")
  finish
endif

" ─── Declarations ────────────────────────────────────────────────────────
syntax keyword mf2Keyword .input .local .match

" ─── Variables ───────────────────────────────────────────────────────────
syntax match mf2Variable /\$[A-Za-z_][A-Za-z0-9_.-]*/

" ─── Functions and attributes ────────────────────────────────────────────
syntax match mf2Function /:[A-Za-z_][A-Za-z0-9_.\-]*\%(:[A-Za-z_][A-Za-z0-9_.\-]*\)\?/
syntax match mf2Attribute /@[A-Za-z_][A-Za-z0-9_.-]*/

" ─── Option names (identifier =) ─────────────────────────────────────────
syntax match mf2Option /[A-Za-z_][A-Za-z0-9_.-]*\ze\s*=/ contained

" ─── Markup tags ─────────────────────────────────────────────────────────
syntax match mf2Tag /\({\s*[#/]\)\@<=[A-Za-z_][A-Za-z0-9_.:\-]*/ contained
syntax region mf2Markup matchgroup=mf2Brace
      \ start=/{[#/]/ end=/}/
      \ contains=mf2Tag,mf2Attribute,mf2Option,mf2QuotedLiteral,mf2Number,mf2Variable,mf2Escape

" ─── Quoted pattern {{ ... }} ────────────────────────────────────────────
syntax region mf2QuotedPattern matchgroup=mf2PatternBrace
      \ start=/{{/ end=/}}/
      \ contains=mf2Expression,mf2Markup,mf2Escape

" ─── Expressions {...} ───────────────────────────────────────────────────
syntax region mf2Expression matchgroup=mf2Brace
      \ start=/{\%([^{#/]\)\@=/ end=/}/
      \ contains=mf2Variable,mf2Function,mf2Attribute,mf2Option,mf2QuotedLiteral,mf2Number,mf2UnquotedLiteral,mf2Escape

" ─── Literals ────────────────────────────────────────────────────────────
syntax region mf2QuotedLiteral matchgroup=mf2Brace
      \ start=/|/ end=/|/
      \ contains=mf2Escape
syntax match mf2Number /-\?\%(0\|[1-9][0-9]*\)\%(\.[0-9]\+\)\?\%([eE][+-]\?[0-9]\+\)\?/ contained
syntax match mf2UnquotedLiteral /[A-Za-z_][A-Za-z0-9_.-]*/ contained
syntax match mf2Catchall /\*/

" ─── Escapes ─────────────────────────────────────────────────────────────
syntax match mf2Escape /\\[\\{}|]/

" ─── Highlight links ─────────────────────────────────────────────────────
highlight default link mf2Keyword         Keyword
highlight default link mf2Variable        Identifier
highlight default link mf2Function        Function
highlight default link mf2Attribute       PreProc
highlight default link mf2Option          Label
highlight default link mf2Tag             Tag
highlight default link mf2QuotedLiteral   String
highlight default link mf2Number          Number
highlight default link mf2UnquotedLiteral String
highlight default link mf2Catchall        Constant
highlight default link mf2Escape          SpecialChar
highlight default link mf2Brace           Delimiter
highlight default link mf2PatternBrace    Delimiter

let b:current_syntax = "mf2"
