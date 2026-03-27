" phosphor.vim — retro green-on-black terminal
" 256-color compatible

set background=dark
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'phosphor'

hi Normal        ctermfg=46   ctermbg=232
hi NonText       ctermfg=232  ctermbg=NONE
hi EndOfBuffer   ctermfg=232  ctermbg=NONE
hi Cursor        ctermfg=232  ctermbg=46
hi CursorLine    ctermbg=233  cterm=NONE
hi LineNr        ctermfg=22   ctermbg=NONE
hi CursorLineNr  ctermfg=28   ctermbg=NONE  cterm=NONE
hi Visual        ctermbg=22
hi Search        ctermfg=232  ctermbg=46
hi StatusLine    ctermfg=22   ctermbg=232  cterm=NONE
hi StatusLineNC  ctermfg=22   ctermbg=232  cterm=NONE
hi VertSplit     ctermfg=232  ctermbg=232  cterm=NONE
hi FoldColumn    ctermfg=232  ctermbg=232
hi Pmenu         ctermfg=46   ctermbg=233
hi PmenuSel      ctermfg=232  ctermbg=46
hi SpellBad      cterm=underline ctermfg=NONE ctermbg=NONE
hi SpellCap      cterm=underline ctermfg=NONE ctermbg=NONE
hi SpellRare     cterm=underline ctermfg=NONE ctermbg=NONE
hi SpellLocal    cterm=underline ctermfg=NONE ctermbg=NONE
hi ErrorMsg      ctermfg=214  ctermbg=NONE
hi WarningMsg    ctermfg=214  ctermbg=NONE
hi ModeMsg       ctermfg=28   cterm=NONE
hi Comment       ctermfg=22   cterm=italic
hi Constant      ctermfg=46
hi String        ctermfg=28
hi Statement     ctermfg=46   cterm=bold
hi Title         ctermfg=46   cterm=bold
hi markdownH1    ctermfg=46   cterm=bold
hi markdownH2    ctermfg=46   cterm=bold
hi markdownH3    ctermfg=28   cterm=bold
hi markdownBold  ctermfg=46   cterm=bold
hi markdownCode  ctermfg=28   ctermbg=233
hi Identifier    ctermfg=46   cterm=NONE
hi Function      ctermfg=46
hi Type          ctermfg=46   cterm=NONE
hi Special       ctermfg=28
hi MatchParen    ctermfg=232  ctermbg=28

if !has('gui_running')
  let &t_SI = "\e[5 q"
  let &t_SR = "\e[3 q"
  let &t_EI = "\e[0 q"
endif
