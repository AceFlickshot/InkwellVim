" inkwell.vim — minimal futurism colorscheme
" Ultra-clean. One accent color. Everything else fades.

set background=dark
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'inkwell'

" Palette — monochrome + ice blue accent
"   bg:      233  (#121212)  almost black
"   bg1:     234  (#1c1c1c)  subtle elevation
"   bg2:     236  (#303030)  selection
"   fg:      248  (#a8a8a8)  muted silver
"   fg1:     252  (#d0d0d0)  bright silver (headings)
"   fg2:     255  (#eeeeee)  white (H1 only)
"   dim:     242  (#6c6c6c)  secondary
"   ghost:   238  (#444444)  barely there
"   ice:     117  (#87d7ff)  the one accent
"   red:     167  (#d75f5f)  errors only
"   green:   108  (#87af87)  success only

" Core
hi Normal        ctermfg=248  ctermbg=233
hi NonText       ctermfg=233  ctermbg=NONE
hi EndOfBuffer   ctermfg=233  ctermbg=NONE

" Cursor — ice blue
hi Cursor        ctermfg=233  ctermbg=117
hi CursorLine    ctermbg=234  cterm=NONE
hi CursorColumn  ctermbg=234

" Line numbers — ghosted
hi LineNr        ctermfg=236  ctermbg=NONE
hi CursorLineNr  ctermfg=242  ctermbg=NONE  cterm=NONE

" Selection
hi Visual        ctermbg=236
hi Search        ctermfg=233  ctermbg=117
hi IncSearch     ctermfg=233  ctermbg=117

" Status — near invisible
hi StatusLine    ctermfg=242  ctermbg=234  cterm=NONE
hi StatusLineNC  ctermfg=236  ctermbg=233  cterm=NONE
hi VertSplit     ctermfg=233  ctermbg=233  cterm=NONE
hi WildMenu      ctermfg=233  ctermbg=117  cterm=NONE

" Foldcolumn — invisible
hi FoldColumn    ctermfg=233  ctermbg=233
hi Folded        ctermfg=238  ctermbg=234

" Popup — clean
hi Pmenu         ctermfg=248  ctermbg=234
hi PmenuSel      ctermfg=233  ctermbg=117
hi PmenuSbar     ctermbg=234
hi PmenuThumb    ctermbg=238

" Tabs
hi TabLine       ctermfg=238  ctermbg=233  cterm=NONE
hi TabLineFill   ctermbg=233
hi TabLineSel    ctermfg=248  ctermbg=234  cterm=NONE

" Spelling — colored text, no underline
hi SpellBad      cterm=NONE  ctermfg=204  ctermbg=NONE  " soft pink
hi SpellCap      cterm=NONE  ctermfg=117  ctermbg=NONE  " ice blue
hi SpellRare     cterm=NONE  ctermfg=179  ctermbg=NONE  " amber
hi SpellLocal    cterm=NONE  ctermfg=150  ctermbg=NONE  " mint green

" Diff
hi DiffAdd       ctermfg=108  ctermbg=234
hi DiffChange    ctermfg=117  ctermbg=234
hi DiffDelete    ctermfg=167  ctermbg=234
hi DiffText      ctermfg=117  ctermbg=236  cterm=NONE

" Messages
hi ErrorMsg      ctermfg=167  ctermbg=NONE
hi WarningMsg    ctermfg=117  ctermbg=NONE
hi MoreMsg       ctermfg=117  ctermbg=NONE
hi Question      ctermfg=117  ctermbg=NONE
hi ModeMsg       ctermfg=242  ctermbg=NONE  cterm=NONE

" Syntax — monochrome, only accent for keywords
hi Comment       ctermfg=238  cterm=italic
hi Constant      ctermfg=248
hi String        ctermfg=242
hi Character     ctermfg=242
hi Number        ctermfg=248
hi Boolean       ctermfg=248
hi Identifier    ctermfg=248  cterm=NONE
hi Function      ctermfg=248
hi Statement     ctermfg=117  cterm=NONE
hi PreProc       ctermfg=242
hi Type          ctermfg=248  cterm=NONE
hi Special       ctermfg=242
hi Underlined    ctermfg=117  cterm=underline
hi Ignore        ctermfg=236
hi Error         ctermfg=167  ctermbg=NONE
hi Todo          ctermfg=117  ctermbg=NONE  cterm=bold
hi Title         ctermfg=255  cterm=bold
hi Directory     ctermfg=117
hi MatchParen    ctermfg=117  ctermbg=236
hi SignColumn    ctermfg=238  ctermbg=233
hi SpecialKey    ctermfg=236
hi Conceal       ctermfg=238  ctermbg=NONE

" Markdown — colorful accents on a silver base
hi markdownH1           ctermfg=117  cterm=bold       " ice blue
hi markdownH2           ctermfg=150  cterm=bold       " mint green
hi markdownH3           ctermfg=179  cterm=bold       " amber
hi markdownH4           ctermfg=245  cterm=NONE
hi markdownH5           ctermfg=242  cterm=NONE
hi markdownH6           ctermfg=238  cterm=NONE
hi markdownItalic       ctermfg=183  cterm=italic     " soft lavender
hi markdownBold         ctermfg=255  cterm=bold
hi markdownBoldItalic   ctermfg=255  cterm=bold,italic
hi markdownCode         ctermfg=109  ctermbg=234      " teal
hi markdownCodeBlock    ctermfg=109  ctermbg=234
hi markdownUrl          ctermfg=238
hi markdownLinkText     ctermfg=117  cterm=underline   " ice blue
hi markdownListMarker   ctermfg=204                    " soft pink
hi markdownRule         ctermfg=236
hi markdownBlockquote   ctermfg=179  cterm=italic      " amber italic

" Cursor shape handled by vimrc.shared (tmux-aware)
