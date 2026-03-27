" inkwell.vim autoload — all implementation lives here
" A 50x prose productivity environment for vim

" No load guard — always pick up latest changes

" ═══════════════════════════════════════════════════════
"  VOID MODE
" ═══════════════════════════════════════════════════════

function! inkwell#void_toggle() abort
  if get(b:, 'inkwell_void_active', 0)
    call s:void_leave()
  else
    call s:void_enter()
  endif
endfunction

function! s:void_enter() abort
  let b:inkwell_void_active = 1
  let b:inkwell_save = {
    \ 'number':        &number,
    \ 'relativenumber': &relativenumber,
    \ 'laststatus':    &laststatus,
    \ 'showmode':      &showmode,
    \ 'ruler':         &ruler,
    \ 'showcmd':       &showcmd,
    \ 'cmdheight':     &cmdheight,
    \ 'signcolumn':    &signcolumn,
    \ 'foldcolumn':    &foldcolumn,
    \ 'cursorline':    &cursorline,
    \ 'colorscheme':   get(g:, 'colors_name', ''),
    \ 'statusline':    &statusline,
    \ 'fillchars':     &fillchars,
    \ 'guicursor':     &guicursor,
    \ 'scrolloff':     &scrolloff,
    \ }

  " Hide all chrome
  setlocal nonumber norelativenumber
  set laststatus=0
  set noshowmode noruler noshowcmd
  set cmdheight=1
  setlocal signcolumn=no
  setlocal cursorline

  " Cyan block cursor (HeloWrite style)
  if has('gui_running')
    set guicursor=n-v-c:block-Cursor,i-ci:ver25-Cursor,r-cr:hor20-Cursor
  else
    let &t_SI = "\e[5 q"
    let &t_SR = "\e[3 q"
    let &t_EI = "\e[1 q"
  endif

  " Make foldcolumn and vert splits invisible
  set fillchars=vert:\ ,fold:\ ,eob:\

  " Apply void colorscheme
  execute 'silent! colorscheme ' . g:inkwell_colorscheme

  " Set terminal cursor color to cyan
  if !has('gui_running')
    silent! execute "!printf '\\e]12;\\#61dafb\\a'"
  endif

  " Center text
  call inkwell#center()

  " Minimal statusline — ghost word count + optional goal progress
  setlocal statusline=%=%{inkwell#statusline_right()}\ \

  " Enable typewriter mode in void
  if g:inkwell_typewriter
    call inkwell#typewriter_on()
  endif

  redraw
  echo ''
endfunction

function! s:void_leave() abort
  let b:inkwell_void_active = 0
  let l:s = b:inkwell_save

  let &number = l:s.number
  let &relativenumber = l:s.relativenumber
  let &laststatus = l:s.laststatus
  let &showmode = l:s.showmode
  let &ruler = l:s.ruler
  let &showcmd = l:s.showcmd
  let &cmdheight = l:s.cmdheight
  let &l:signcolumn = l:s.signcolumn
  let &l:foldcolumn = l:s.foldcolumn
  let &l:cursorline = l:s.cursorline
  let &statusline = l:s.statusline
  let &fillchars = l:s.fillchars
  let &scrolloff = l:s.scrolloff

  if !empty(l:s.colorscheme)
    execute 'silent! colorscheme ' . l:s.colorscheme
  endif

  if has('gui_running')
    let &guicursor = l:s.guicursor
  else
    silent! execute "!printf '\\e]112\\a'"
  endif

  " Turn off focus mode if it was on
  if get(b:, 'inkwell_focus_active', 0)
    call inkwell#focus_off()
  endif

  redraw
  echo 'Inkwell: void mode off'
endfunction

" ═══════════════════════════════════════════════════════
"  TEXT CENTERING
" ═══════════════════════════════════════════════════════

function! inkwell#center() abort
  if !get(b:, 'inkwell_void_active', 0)
    return
  endif
  let l:width = winwidth(0)
  let l:tw = g:inkwell_text_width
  let l:margin = (l:width - l:tw) / 2
  if l:margin < 0
    let l:margin = 0
  endif
  let &l:foldcolumn = min([l:margin, 12])
  if l:margin > 12
    let &l:textwidth = l:tw
  endif
endfunction

function! inkwell#on_resize() abort
  if get(b:, 'inkwell_void_active', 0)
    call inkwell#center()
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  ADJUSTABLE TEXT WIDTH
" ═══════════════════════════════════════════════════════

function! inkwell#width(direction) abort
  if a:direction ==# '+'
    let g:inkwell_text_width = min([g:inkwell_text_width + 5, 120])
  elseif a:direction ==# '-'
    let g:inkwell_text_width = max([g:inkwell_text_width - 5, 40])
  endif
  call inkwell#center()
  echo 'Inkwell: text width ' . g:inkwell_text_width
endfunction

" ═══════════════════════════════════════════════════════
"  WORD COUNT + STATUSLINE
" ═══════════════════════════════════════════════════════

function! inkwell#wordcount() abort
  if &filetype =~# 'markdown\|text\|tex'
    let l:wc = wordcount()
    if mode() ==# 'v' || mode() ==# 'V'
      return get(l:wc, 'visual_words', 0) . 'w sel'
    endif
    return l:wc.words . 'w'
  endif
  return ''
endfunction

function! inkwell#reading_time() abort
  if &filetype =~# 'markdown\|text\|tex'
    let l:words = wordcount().words
    let l:mins = l:words / g:inkwell_wpm
    if l:mins < 1
      return '<1 min read'
    endif
    return l:mins . ' min read'
  endif
  return ''
endfunction

" Combined statusline for void mode
function! inkwell#statusline_right() abort
  let l:parts = []
  " Word count
  let l:wc = inkwell#wordcount()
  if !empty(l:wc)
    call add(l:parts, l:wc)
  endif
  " Reading time
  let l:rt = inkwell#reading_time()
  if !empty(l:rt)
    call add(l:parts, l:rt)
  endif
  " Goal progress
  if get(g:, 'inkwell_goal', 0) > 0
    let l:progress = inkwell#goal_progress()
    if !empty(l:progress)
      call add(l:parts, l:progress)
    endif
  endif
  " Sprint timer
  if get(s:, 'sprint_active', 0)
    let l:timer = inkwell#sprint_display()
    if !empty(l:timer)
      call add(l:parts, l:timer)
    endif
  endif
  return join(l:parts, '  ')
endfunction

" ═══════════════════════════════════════════════════════
"  FOCUS MODE (dim everything except current paragraph)
" ═══════════════════════════════════════════════════════

function! inkwell#focus_toggle() abort
  if get(b:, 'inkwell_focus_active', 0)
    call inkwell#focus_off()
  else
    call inkwell#focus_on()
  endif
endfunction

function! inkwell#focus_on() abort
  let b:inkwell_focus_active = 1

  " Define the dimmed color for unfocused text
  hi InkwellDim guifg=#393B44 ctermfg=237
  hi InkwellFocus guifg=#C5C9C7 ctermfg=250

  " Use match to dim everything, then highlight current paragraph
  call s:focus_update()

  augroup inkwell_focus
    autocmd!
    autocmd CursorMoved,CursorMovedI <buffer> call s:focus_update()
  augroup END
  echo 'Inkwell: focus mode on'
endfunction

function! inkwell#focus_off() abort
  let b:inkwell_focus_active = 0
  silent! call matchdelete(get(b:, 'inkwell_dim_match', -1))
  silent! call matchdelete(get(b:, 'inkwell_focus_match', -1))
  augroup inkwell_focus
    autocmd!
  augroup END
  " Reset syntax highlighting
  syntax sync fromstart
  echo 'Inkwell: focus mode off'
endfunction

function! s:focus_update() abort
  " Remove old matches
  silent! call matchdelete(get(b:, 'inkwell_dim_match', -1))
  silent! call matchdelete(get(b:, 'inkwell_focus_match', -1))

  " Find current paragraph boundaries
  let l:cur = line('.')
  let l:start = l:cur
  let l:end = l:cur

  " Walk backwards to find paragraph start
  while l:start > 1 && getline(l:start - 1) !~# '^\s*$'
    let l:start -= 1
  endwhile

  " Walk forwards to find paragraph end
  let l:last = line('$')
  while l:end < l:last && getline(l:end + 1) !~# '^\s*$'
    let l:end += 1
  endwhile

  " Dim everything
  let b:inkwell_dim_match = matchadd('InkwellDim', '.*', 10)

  " Highlight current paragraph (higher priority)
  if l:start == l:end
    let b:inkwell_focus_match = matchadd('InkwellFocus', '\%' . l:start . 'l.*', 20)
  else
    let b:inkwell_focus_match = matchadd('InkwellFocus', '\%>' . (l:start - 1) . 'l\%<' . (l:end + 1) . 'l.*', 20)
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  WORD GOAL + PROGRESS
" ═══════════════════════════════════════════════════════

function! inkwell#goal_set(target) abort
  let g:inkwell_goal = str2nr(a:target)
  let g:inkwell_goal_start = wordcount().words
  echo 'Inkwell: goal set — ' . g:inkwell_goal . ' words'
endfunction

function! inkwell#goal_clear() abort
  let g:inkwell_goal = 0
  let g:inkwell_goal_start = 0
  echo 'Inkwell: goal cleared'
endfunction

function! inkwell#goal_progress() abort
  if g:inkwell_goal <= 0
    return ''
  endif
  let l:current = wordcount().words
  let l:written = l:current - g:inkwell_goal_start
  if l:written < 0
    let l:written = 0
  endif
  let l:pct = (l:written * 100) / g:inkwell_goal
  if l:pct > 100
    let l:pct = 100
  endif

  " Build progress bar: [████░░░░░░] 45%
  let l:bar_width = 10
  let l:filled = (l:pct * l:bar_width) / 100
  let l:empty = l:bar_width - l:filled
  let l:bar = repeat('#', l:filled) . repeat('-', l:empty)

  if l:pct >= 100
    return '[' . l:bar . '] DONE! +' . l:written . 'w'
  endif
  return '[' . l:bar . '] ' . l:written . '/' . g:inkwell_goal . 'w'
endfunction

" ═══════════════════════════════════════════════════════
"  SPRINT TIMER (Pomodoro-style writing sprints)
" ═══════════════════════════════════════════════════════

let s:sprint_active = 0
let s:sprint_end = 0
let s:sprint_start_words = 0
let s:sprint_timer_id = -1

function! inkwell#sprint_start(minutes) abort
  let l:mins = str2nr(a:minutes)
  if l:mins <= 0
    let l:mins = 25
  endif
  let s:sprint_active = 1
  let s:sprint_end = localtime() + (l:mins * 60)
  let s:sprint_start_words = wordcount().words

  " Start a repeating timer to update statusline
  if has('timers')
    let s:sprint_timer_id = timer_start(1000, function('s:sprint_tick'), {'repeat': -1})
  endif

  echo 'Inkwell: sprint started — ' . l:mins . ' minutes. Write!'
endfunction

function! inkwell#sprint_stop() abort
  let l:words_written = wordcount().words - s:sprint_start_words
  let s:sprint_active = 0
  if s:sprint_timer_id >= 0
    call timer_stop(s:sprint_timer_id)
    let s:sprint_timer_id = -1
  endif
  echo 'Inkwell: sprint done — ' . l:words_written . ' words written!'
  " Log the sprint
  call s:stats_log_sprint(l:words_written)
endfunction

function! s:sprint_tick(timer_id) abort
  if !s:sprint_active
    call timer_stop(a:timer_id)
    return
  endif
  let l:remaining = s:sprint_end - localtime()
  if l:remaining <= 0
    call inkwell#sprint_stop()
    " Ring the bell
    echohl WarningMsg | echo 'INKWELL: SPRINT COMPLETE!' | echohl None
    execute "normal! \<Esc>"
  endif
  " Force statusline redraw
  redrawstatus
endfunction

function! inkwell#sprint_display() abort
  if !s:sprint_active
    return ''
  endif
  let l:remaining = s:sprint_end - localtime()
  if l:remaining <= 0
    return 'DONE'
  endif
  let l:mins = l:remaining / 60
  let l:secs = l:remaining % 60
  let l:words = wordcount().words - s:sprint_start_words
  return printf('%d:%02d +%dw', l:mins, l:secs, l:words)
endfunction

" ═══════════════════════════════════════════════════════
"  HEADING NAVIGATION (markdown)
" ═══════════════════════════════════════════════════════

function! inkwell#heading_next() abort
  call search('^#\+\s', 'W')
endfunction

function! inkwell#heading_prev() abort
  call search('^#\+\s', 'bW')
endfunction

" Jump to heading by level or list all headings
function! inkwell#heading_list() abort
  let l:headings = []
  let l:lnum = 1
  let l:last = line('$')
  while l:lnum <= l:last
    let l:line = getline(l:lnum)
    if l:line =~# '^#\+\s'
      let l:level = len(matchstr(l:line, '^#\+'))
      let l:text = substitute(l:line, '^#\+\s*', '', '')
      let l:indent = repeat('  ', l:level - 1)
      call add(l:headings, printf('%4d: %s%s', l:lnum, l:indent, l:text))
    endif
    let l:lnum += 1
  endwhile
  if empty(l:headings)
    echo 'Inkwell: no headings found'
    return
  endif
  " Use location list for heading outline
  let l:loclist = []
  let l:lnum2 = 1
  let l:last2 = line('$')
  while l:lnum2 <= l:last2
    let l:line2 = getline(l:lnum2)
    if l:line2 =~# '^#\+\s'
      call add(l:loclist, {'bufnr': bufnr('%'), 'lnum': l:lnum2, 'text': l:line2})
    endif
    let l:lnum2 += 1
  endwhile
  call setloclist(0, l:loclist)
  lopen
  echo 'Inkwell: ' . len(l:loclist) . ' headings'
endfunction

" ═══════════════════════════════════════════════════════
"  MARKDOWN FOLDING
" ═══════════════════════════════════════════════════════

function! inkwell#fold_enable() abort
  setlocal foldmethod=expr
  setlocal foldexpr=inkwell#fold_level(v:lnum)
  setlocal foldtext=inkwell#fold_text()
  setlocal foldenable
  setlocal foldlevel=1
  echo 'Inkwell: folding enabled'
endfunction

function! inkwell#fold_level(lnum) abort
  let l:line = getline(a:lnum)
  if l:line =~# '^######\s'
    return '>6'
  elseif l:line =~# '^#####\s'
    return '>5'
  elseif l:line =~# '^####\s'
    return '>4'
  elseif l:line =~# '^###\s'
    return '>3'
  elseif l:line =~# '^##\s'
    return '>2'
  elseif l:line =~# '^#\s'
    return '>1'
  endif
  return '='
endfunction

function! inkwell#fold_text() abort
  let l:line = getline(v:foldstart)
  let l:lines = v:foldend - v:foldstart
  " Count words in fold
  let l:words = 0
  let l:i = v:foldstart
  while l:i <= v:foldend
    let l:words += len(split(getline(l:i)))
    let l:i += 1
  endwhile
  return l:line . '  [' . l:lines . ' lines, ' . l:words . 'w]'
endfunction

" ═══════════════════════════════════════════════════════
"  AUTO-SAVE
" ═══════════════════════════════════════════════════════

function! inkwell#autosave_toggle() abort
  if get(g:, 'inkwell_autosave_active', 0)
    call inkwell#autosave_off()
  else
    call inkwell#autosave_on()
  endif
endfunction

function! inkwell#autosave_on() abort
  let g:inkwell_autosave_active = 1
  augroup inkwell_autosave
    autocmd!
    autocmd CursorHold,CursorHoldI * call s:autosave_tick()
    autocmd InsertLeave * call s:autosave_tick()
  augroup END
  " Set updatetime for autosave interval
  let &updatetime = g:inkwell_autosave_interval * 1000
  echo 'Inkwell: auto-save on (' . g:inkwell_autosave_interval . 's)'
endfunction

function! inkwell#autosave_off() abort
  let g:inkwell_autosave_active = 0
  augroup inkwell_autosave
    autocmd!
  augroup END
  set updatetime=4000
  echo 'Inkwell: auto-save off'
endfunction

function! s:autosave_tick() abort
  if &modified && filewritable(expand('%:p'))
    silent write
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  RECENT FILES
" ═══════════════════════════════════════════════════════

let s:recent_file = expand('~/.vim/inkwell_recent')

function! inkwell#recent_add() abort
  let l:file = expand('%:p')
  if empty(l:file) || !filereadable(l:file)
    return
  endif
  " Don't track temp files or help
  if l:file =~# '/tmp/\|\.git/'
    return
  endif
  let l:recent = s:recent_load()
  " Remove if already in list
  call filter(l:recent, 'v:val !=# l:file')
  " Add to front
  call insert(l:recent, l:file)
  " Keep only 10
  if len(l:recent) > 10
    let l:recent = l:recent[:9]
  endif
  call writefile(l:recent, s:recent_file)
endfunction

function! s:recent_load() abort
  if filereadable(s:recent_file)
    return filter(readfile(s:recent_file), 'filereadable(v:val)')
  endif
  return []
endfunction

function! inkwell#recent_list() abort
  let l:recent = s:recent_load()
  if empty(l:recent)
    echo 'Inkwell: no recent files'
    return
  endif
  " Display as numbered list
  let l:display = []
  let l:i = 1
  for l:f in l:recent
    call add(l:display, printf('%2d. %s', l:i, fnamemodify(l:f, ':~:.')))
    let l:i += 1
  endfor
  echo join(l:display, "\n")
  let l:choice = input('Open file (1-' . len(l:recent) . '): ')
  if !empty(l:choice)
    let l:idx = str2nr(l:choice) - 1
    if l:idx >= 0 && l:idx < len(l:recent)
      execute 'edit ' . fnameescape(l:recent[l:idx])
    endif
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  WORD FREQUENCY / OVERUSE DETECTION
" ═══════════════════════════════════════════════════════

function! inkwell#wordfreq() abort
  " Get all words in buffer
  let l:text = join(getline(1, '$'), ' ')
  let l:text = tolower(l:text)
  " Strip markdown syntax
  let l:text = substitute(l:text, '#\+\|[*_`\[\]()!]', ' ', 'g')
  let l:words = split(l:text, '[^a-z'']\+')

  " Count frequencies, skip short words
  let l:freq = {}
  for l:w in l:words
    if len(l:w) >= 4
      let l:freq[l:w] = get(l:freq, l:w, 0) + 1
    endif
  endfor

  " Sort by frequency descending
  let l:sorted = []
  for [l:word, l:count] in items(l:freq)
    if l:count >= 3
      call add(l:sorted, [l:count, l:word])
    endif
  endfor
  call sort(l:sorted, {a, b -> b[0] - a[0]})

  if empty(l:sorted)
    echo 'Inkwell: no overused words (3+ occurrences of 4+ letter words)'
    return
  endif

  " Show top 20 in a scratch buffer
  let l:lines = ['Inkwell — Word Frequency (overused words)', '']
  let l:shown = 0
  for [l:count, l:word] in l:sorted
    call add(l:lines, printf('  %3dx  %s', l:count, l:word))
    let l:shown += 1
    if l:shown >= 20
      break
    endif
  endfor
  call add(l:lines, '')
  call add(l:lines, 'Tip: use / to search for these words and vary your language')

  " Open in preview window
  silent! pclose
  new
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  setlocal filetype=text
  call setline(1, l:lines)
  setlocal nomodifiable
  resize 25
  echo 'Inkwell: word frequency analysis'
endfunction

" Highlight overused words in buffer
function! inkwell#wordfreq_highlight() abort
  " Clear previous highlights
  call inkwell#wordfreq_clear()

  let l:text = join(getline(1, '$'), ' ')
  let l:text = tolower(l:text)
  let l:text = substitute(l:text, '#\+\|[*_`\[\]()!]', ' ', 'g')
  let l:words = split(l:text, '[^a-z'']\+')

  let l:freq = {}
  for l:w in l:words
    if len(l:w) >= 4
      let l:freq[l:w] = get(l:freq, l:w, 0) + 1
    endif
  endfor

  hi InkwellOverused ctermfg=204 cterm=underline        " soft pink
  let b:inkwell_freq_matches = []
  for [l:word, l:count] in items(l:freq)
    if l:count >= 5
      let l:id = matchadd('InkwellOverused', '\c\<' . l:word . '\>', 15)
      call add(b:inkwell_freq_matches, l:id)
    endif
  endfor
  echo 'Inkwell: highlighted words appearing 5+ times'
endfunction

function! inkwell#wordfreq_clear() abort
  if exists('b:inkwell_freq_matches')
    for l:id in b:inkwell_freq_matches
      silent! call matchdelete(l:id)
    endfor
    let b:inkwell_freq_matches = []
  endif
  echo 'Inkwell: highlights cleared'
endfunction

" ═══════════════════════════════════════════════════════
"  WRITING STATS PERSISTENCE
" ═══════════════════════════════════════════════════════

let s:stats_file = expand('~/.vim/inkwell_stats.csv')

function! inkwell#stats_log() abort
  let l:today = strftime('%Y-%m-%d')
  let l:file = expand('%:t')
  let l:words = wordcount().words
  let l:line = l:today . ',' . l:file . ',' . l:words . ',' . strftime('%H:%M')
  " Append to CSV
  if filereadable(s:stats_file)
    let l:existing = readfile(s:stats_file)
  else
    let l:existing = ['date,file,words,time']
  endif
  call add(l:existing, l:line)
  call writefile(l:existing, s:stats_file)
endfunction

function! s:stats_log_sprint(words_written) abort
  let l:today = strftime('%Y-%m-%d')
  let l:file = expand('%:t')
  let l:line = l:today . ',' . l:file . ',sprint:' . a:words_written . ',' . strftime('%H:%M')
  if filereadable(s:stats_file)
    let l:existing = readfile(s:stats_file)
  else
    let l:existing = ['date,file,words,time']
  endif
  call add(l:existing, l:line)
  call writefile(l:existing, s:stats_file)
endfunction

function! inkwell#stats_show() abort
  if !filereadable(s:stats_file)
    echo 'Inkwell: no stats yet — start writing!'
    return
  endif
  let l:lines = readfile(s:stats_file)
  if len(l:lines) <= 1
    echo 'Inkwell: no stats yet'
    return
  endif

  " Parse stats
  let l:today = strftime('%Y-%m-%d')
  let l:today_words = 0
  let l:total_entries = 0
  let l:days = {}
  let l:sprints = 0
  let l:sprint_words = 0

  for l:line in l:lines[1:]
    let l:parts = split(l:line, ',')
    if len(l:parts) >= 3
      let l:date = l:parts[0]
      let l:words_str = l:parts[2]
      if l:words_str =~# '^sprint:'
        let l:sprints += 1
        let l:sprint_words += str2nr(substitute(l:words_str, 'sprint:', '', ''))
      else
        let l:days[l:date] = str2nr(l:words_str)
        if l:date ==# l:today
          let l:today_words = str2nr(l:words_str)
        endif
      endif
      let l:total_entries += 1
    endif
  endfor

  " Calculate streak
  let l:streak = 0
  let l:check_date = l:today
  while has_key(l:days, l:check_date)
    let l:streak += 1
    " Go back one day (approximate — just subtract from the date string)
    let l:check_date = strftime('%Y-%m-%d', strptime('%Y-%m-%d', l:check_date) - 86400)
    if l:check_date ==# l:today
      break
    endif
  endwhile

  let l:display = [
    \ 'Inkwell — Writing Stats',
    \ '',
    \ '  Today:      ' . l:today_words . ' words',
    \ '  Streak:     ' . l:streak . ' days',
    \ '  Sprints:    ' . l:sprints . ' (' . l:sprint_words . 'w total)',
    \ '  Days logged: ' . len(l:days),
    \ '',
    \ '  Recent:',
    \ ]

  " Show last 7 days
  let l:sorted_days = sort(keys(l:days))
  let l:recent = l:sorted_days[max([0, len(l:sorted_days) - 7]):]
  for l:d in reverse(l:recent)
    call add(l:display, '    ' . l:d . '  ' . l:days[l:d] . 'w')
  endfor

  " Open in scratch buffer
  silent! pclose
  new
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  call setline(1, l:display)
  setlocal nomodifiable
  resize 20
endfunction

" ═══════════════════════════════════════════════════════
"  ONE-KEY GIT
" ═══════════════════════════════════════════════════════

function! inkwell#git_push() abort
  if &modified
    write
  endif

  let l:file = expand('%:t')
  let l:dir = expand('%:p:h')
  let l:wc = wordcount().words

  let l:check = system('cd ' . shellescape(l:dir) . ' && git rev-parse --is-inside-work-tree 2>&1')
  if v:shell_error
    echohl ErrorMsg | echo 'Inkwell: not a git repository' | echohl None
    return
  endif

  let l:msg = 'Update ' . l:file . ' — ' . l:wc . ' words'

  echo 'Inkwell: pushing...'

  let l:cmd = 'cd ' . shellescape(l:dir)
    \ . ' && git add ' . shellescape(l:file)
    \ . ' && git commit -m ' . shellescape(l:msg)
    \ . ' && git push 2>&1'

  if has('job')
    call job_start(['/bin/sh', '-c', l:cmd], {
      \ 'out_cb': function('s:git_out'),
      \ 'err_cb': function('s:git_out'),
      \ 'exit_cb': function('s:git_done'),
      \ })
  else
    let l:result = system(l:cmd)
    if v:shell_error
      echohl ErrorMsg | echo 'Inkwell: ' . substitute(l:result, '\n', ' ', 'g') | echohl None
    else
      echo 'Inkwell: pushed — ' . l:msg
    endif
  endif
endfunction

function! inkwell#git_pull() abort
  let l:dir = expand('%:p:h')
  let l:check = system('cd ' . shellescape(l:dir) . ' && git rev-parse --is-inside-work-tree 2>&1')
  if v:shell_error
    echohl ErrorMsg | echo 'Inkwell: not a git repository' | echohl None
    return
  endif

  echo 'Inkwell: pulling...'
  let l:cmd = 'cd ' . shellescape(l:dir) . ' && git pull 2>&1'
  let l:result = system(l:cmd)
  if v:shell_error
    echohl ErrorMsg | echo 'Inkwell: ' . substitute(l:result, '\n', ' ', 'g')[:80] | echohl None
  else
    edit!
    echo 'Inkwell: pulled and reloaded'
  endif
endfunction

let s:git_output = ''

function! s:git_out(channel, msg) abort
  let s:git_output .= a:msg . ' '
endfunction

function! s:git_done(job, status) abort
  if a:status == 0
    echon "\r"
    echo 'Inkwell: pushed — ' . expand('%:t')
  else
    if s:git_output =~# 'nothing to commit\|no changes'
      echo 'Inkwell: nothing to push'
    else
      echohl ErrorMsg
      echo 'Inkwell: git error — ' . substitute(s:git_output, '\n', ' ', 'g')[:80]
      echohl None
    endif
  endif
  let s:git_output = ''
endfunction

" ═══════════════════════════════════════════════════════
"  DAILY NOTE
" ═══════════════════════════════════════════════════════

function! inkwell#daily() abort
  let l:dir = expand(g:inkwell_notes_dir)
  if !isdirectory(l:dir)
    call mkdir(l:dir, 'p')
  endif

  let l:date = strftime('%Y-%m-%d')
  let l:file = l:dir . '/' . l:date . '.md'

  if !filereadable(l:file)
    let l:header = strftime('# %A, %B %d, %Y')
    call writefile([l:header, '', ''], l:file)
  endif

  execute 'edit ' . fnameescape(l:file)
  normal! G
  echo 'Inkwell: daily note — ' . l:date
endfunction

" ═══════════════════════════════════════════════════════
"  PARAGRAPH SPACING
" ═══════════════════════════════════════════════════════

function! inkwell#spacing_toggle() abort
  if get(b:, 'inkwell_spacing', 0)
    let b:inkwell_spacing = 0
    silent! iunmap <buffer> <CR>
    echo 'Inkwell: paragraph spacing off'
  else
    let b:inkwell_spacing = 1
    inoremap <buffer> <CR> <CR><CR>
    echo 'Inkwell: paragraph spacing on'
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  SESSION SAVE / RESTORE
" ═══════════════════════════════════════════════════════

let s:session_file = expand('~/.vim/inkwell_session')

function! inkwell#session_save() abort
  let l:file = expand('%:p')
  if empty(l:file) || !filereadable(l:file)
    return
  endif
  let l:pos = line('.') . ',' . col('.')
  let l:void = get(b:, 'inkwell_void_active', 0)
  call writefile([l:file, l:pos, l:void], s:session_file)
  " Also log stats
  call inkwell#stats_log()
  " Also track recent file
  call inkwell#recent_add()
endfunction

function! inkwell#session_restore() abort
  if !filereadable(s:session_file)
    return
  endif
  if argc() > 0
    return
  endif

  let l:lines = readfile(s:session_file)
  if len(l:lines) < 2
    return
  endif

  let l:file = l:lines[0]
  if !filereadable(l:file)
    return
  endif

  execute 'edit ' . fnameescape(l:file)

  let l:parts = split(l:lines[1], ',')
  if len(l:parts) == 2
    call cursor(str2nr(l:parts[0]), str2nr(l:parts[1]))
  endif

  if len(l:lines) >= 3 && l:lines[2] ==# '1'
    call inkwell#void_toggle()
  endif

  echo 'Inkwell: restored ' . fnamemodify(l:file, ':t')
endfunction

" ═══════════════════════════════════════════════════════
"  SCRATCH BUFFER (quick capture without leaving)
" ═══════════════════════════════════════════════════════

function! inkwell#scratch() abort
  " Open a small scratch buffer at the bottom for quick notes
  let l:scratch_name = 'inkwell-scratch'
  let l:existing = bufnr(l:scratch_name)
  if l:existing != -1 && bufloaded(l:existing)
    execute 'sbuffer ' . l:existing
    return
  endif
  botright 10new
  setlocal buftype=nofile bufhidden=hide noswapfile
  execute 'file ' . l:scratch_name
  setlocal filetype=markdown
  call setline(1, ['# Scratch — ' . strftime('%H:%M'), ''])
  normal! G
  startinsert
endfunction

" ═══════════════════════════════════════════════════════
"  QUICK APPEND TO DAILY NOTE (without switching)
" ═══════════════════════════════════════════════════════

function! inkwell#jot(text) abort
  let l:dir = expand(g:inkwell_notes_dir)
  if !isdirectory(l:dir)
    call mkdir(l:dir, 'p')
  endif
  let l:date = strftime('%Y-%m-%d')
  let l:file = l:dir . '/' . l:date . '.md'

  if !filereadable(l:file)
    let l:header = strftime('# %A, %B %d, %Y')
    call writefile([l:header, ''], l:file)
  endif

  " Append the jot
  let l:existing = readfile(l:file)
  call add(l:existing, '- ' . a:text . ' (' . strftime('%H:%M') . ')')
  call writefile(l:existing, l:file)
  echo 'Inkwell: jotted to daily note'
endfunction

" ═══════════════════════════════════════════════════════
"  HEMINGWAY MODE (no backspace — write forward only)
" ═══════════════════════════════════════════════════════

function! inkwell#hemingway_toggle() abort
  if get(b:, 'inkwell_hemingway', 0)
    call inkwell#hemingway_off()
  else
    call inkwell#hemingway_on()
  endif
endfunction

function! inkwell#hemingway_on() abort
  let b:inkwell_hemingway = 1
  " Disable all deletion keys in insert mode
  inoremap <buffer> <BS> <Nop>
  inoremap <buffer> <Del> <Nop>
  inoremap <buffer> <C-w> <Nop>
  inoremap <buffer> <C-u> <Nop>
  inoremap <buffer> <C-h> <Nop>
  echohl WarningMsg | echo 'Inkwell: HEMINGWAY MODE — no backspace. Write forward.' | echohl None
endfunction

function! inkwell#hemingway_off() abort
  let b:inkwell_hemingway = 0
  silent! iunmap <buffer> <BS>
  silent! iunmap <buffer> <Del>
  silent! iunmap <buffer> <C-w>
  silent! iunmap <buffer> <C-u>
  silent! iunmap <buffer> <C-h>
  echo 'Inkwell: hemingway mode off — you can delete again'
endfunction

" ═══════════════════════════════════════════════════════
"  READABILITY SCORING (Flesch-Kincaid)
" ═══════════════════════════════════════════════════════

function! inkwell#readability() abort
  let l:text = join(getline(1, '$'), ' ')
  " Strip markdown
  let l:text = substitute(l:text, '#\+\|[*_`\[\]()!]', ' ', 'g')
  let l:text = substitute(l:text, '\s\+', ' ', 'g')

  " Count sentences (rough: . ! ? followed by space or end)
  let l:sentences = len(split(l:text, '[.!?]\+\s*'))
  if l:sentences < 1
    let l:sentences = 1
  endif

  " Count words
  let l:words_list = split(l:text, '\s\+')
  let l:words = len(l:words_list)
  if l:words < 1
    echo 'Inkwell: not enough text to score'
    return
  endif

  " Count syllables (approximate)
  let l:syllables = 0
  for l:w in l:words_list
    let l:syllables += s:count_syllables(l:w)
  endfor

  " Flesch Reading Ease: 206.835 - 1.015*(words/sentences) - 84.6*(syllables/words)
  let l:fre = 2068350 - (10150 * l:words / l:sentences) - (846000 * l:syllables / l:words)
  let l:fre = l:fre / 10000

  " Flesch-Kincaid Grade: 0.39*(words/sentences) + 11.8*(syllables/words) - 15.59
  let l:fkg = (390 * l:words / l:sentences + 11800 * l:syllables / l:words - 15590) / 1000

  " Avg sentence length
  let l:avg_sent = l:words / l:sentences

  " Determine grade label
  let l:label = 'College'
  if l:fre >= 90
    let l:label = '5th grade (very easy)'
  elseif l:fre >= 80
    let l:label = '6th grade (easy)'
  elseif l:fre >= 70
    let l:label = '7th grade (fairly easy)'
  elseif l:fre >= 60
    let l:label = '8th-9th grade (standard)'
  elseif l:fre >= 50
    let l:label = '10th-12th grade (fairly hard)'
  elseif l:fre >= 30
    let l:label = 'College (hard)'
  else
    let l:label = 'College graduate (very hard)'
  endif

  let l:display = [
    \ 'Inkwell — Readability Analysis',
    \ '',
    \ '  Words:           ' . l:words,
    \ '  Sentences:       ' . l:sentences,
    \ '  Avg sent length: ' . l:avg_sent . ' words',
    \ '  Syllables:       ' . l:syllables,
    \ '',
    \ '  Flesch Reading Ease:  ' . l:fre . '/100',
    \ '  Flesch-Kincaid Grade: ' . l:fkg,
    \ '  Level: ' . l:label,
    \ '',
    \ '  Target for most prose: 60-70 (8th-9th grade)',
    \ '  Hemingway wrote at ~5th grade level',
    \ ]

  silent! pclose
  new
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  call setline(1, l:display)
  setlocal nomodifiable
  resize 16
endfunction

function! s:count_syllables(word) abort
  let l:w = tolower(a:word)
  let l:w = substitute(l:w, '[^a-z]', '', 'g')
  if len(l:w) <= 2
    return 1
  endif
  " Remove trailing e
  let l:w = substitute(l:w, 'e$', '', '')
  " Count vowel groups
  let l:count = len(split(l:w, '[^aeiouy]\+'))
  if l:count < 1
    let l:count = 1
  endif
  return l:count
endfunction

" ═══════════════════════════════════════════════════════
"  SECTION WORD COUNTS
" ═══════════════════════════════════════════════════════

function! inkwell#section_counts() abort
  let l:sections = []
  let l:current_heading = 'Before first heading'
  let l:current_level = 0
  let l:current_words = 0
  let l:lnum = 1
  let l:last = line('$')

  while l:lnum <= l:last
    let l:line = getline(l:lnum)
    if l:line =~# '^#\+\s'
      " Save previous section
      if l:current_words > 0 || l:current_heading !=# 'Before first heading'
        call add(l:sections, [l:current_level, l:current_heading, l:current_words])
      endif
      let l:current_level = len(matchstr(l:line, '^#\+'))
      let l:current_heading = substitute(l:line, '^#\+\s*', '', '')
      let l:current_words = 0
    else
      let l:current_words += len(split(l:line))
    endif
    let l:lnum += 1
  endwhile

  " Save last section
  if l:current_words > 0 || l:current_heading !=# 'Before first heading'
    call add(l:sections, [l:current_level, l:current_heading, l:current_words])
  endif

  if empty(l:sections)
    echo 'Inkwell: no sections found'
    return
  endif

  let l:total = 0
  let l:display = ['Inkwell — Section Word Counts', '']
  for [l:level, l:heading, l:words] in l:sections
    let l:indent = repeat('  ', l:level)
    let l:bar_len = l:words / 20
    if l:bar_len > 30
      let l:bar_len = 30
    endif
    let l:bar = repeat('|', l:bar_len)
    call add(l:display, printf('%s%-30s %5dw  %s', l:indent, l:heading[:29], l:words, l:bar))
    let l:total += l:words
  endfor
  call add(l:display, '')
  call add(l:display, printf('  TOTAL: %dw (%s)', l:total, inkwell#reading_time()))

  silent! pclose
  new
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  call setline(1, l:display)
  setlocal nomodifiable
  resize min([len(l:display) + 2, 25])
endfunction

" ═══════════════════════════════════════════════════════
"  DRAFT SNAPSHOTS (lightweight versioning without git)
" ═══════════════════════════════════════════════════════

function! inkwell#snapshot_save(name) abort
  let l:file = expand('%:p')
  if empty(l:file)
    echo 'Inkwell: no file to snapshot'
    return
  endif
  let l:snap_dir = expand('~/.vim/inkwell_snapshots/' . fnamemodify(l:file, ':t:r'))
  if !isdirectory(l:snap_dir)
    call mkdir(l:snap_dir, 'p')
  endif

  let l:timestamp = strftime('%Y%m%d_%H%M%S')
  let l:label = empty(a:name) ? l:timestamp : a:name . '_' . l:timestamp
  let l:snap_file = l:snap_dir . '/' . l:label . '.' . fnamemodify(l:file, ':e')

  let l:content = getline(1, '$')
  call writefile(l:content, l:snap_file)
  let l:wc = wordcount().words
  echo 'Inkwell: snapshot saved — "' . l:label . '" (' . l:wc . 'w)'
endfunction

function! inkwell#snapshot_list() abort
  let l:file = expand('%:p')
  if empty(l:file)
    echo 'Inkwell: no file open'
    return
  endif
  let l:snap_dir = expand('~/.vim/inkwell_snapshots/' . fnamemodify(l:file, ':t:r'))
  if !isdirectory(l:snap_dir)
    echo 'Inkwell: no snapshots for this file'
    return
  endif

  let l:snaps = glob(l:snap_dir . '/*', 0, 1)
  if empty(l:snaps)
    echo 'Inkwell: no snapshots found'
    return
  endif

  " Sort by modification time (newest first)
  call sort(l:snaps, {a, b -> getftime(b) - getftime(a)})

  let l:display = ['Inkwell — Snapshots for ' . fnamemodify(l:file, ':t'), '']
  let l:i = 1
  for l:s in l:snaps
    let l:name = fnamemodify(l:s, ':t:r')
    let l:size = len(readfile(l:s))
    call add(l:display, printf('%2d. %s  (%d lines)', l:i, l:name, l:size))
    let l:i += 1
  endfor
  call add(l:display, '')
  call add(l:display, 'Enter number to diff, or q to quit')

  echo join(l:display, "\n")
  let l:choice = input('Diff snapshot: ')
  if !empty(l:choice) && l:choice !=# 'q'
    let l:idx = str2nr(l:choice) - 1
    if l:idx >= 0 && l:idx < len(l:snaps)
      execute 'vertical diffsplit ' . fnameescape(l:snaps[l:idx])
    endif
  endif
endfunction

function! inkwell#snapshot_restore() abort
  let l:file = expand('%:p')
  let l:snap_dir = expand('~/.vim/inkwell_snapshots/' . fnamemodify(l:file, ':t:r'))
  if !isdirectory(l:snap_dir)
    echo 'Inkwell: no snapshots'
    return
  endif
  let l:snaps = sort(glob(l:snap_dir . '/*', 0, 1), {a, b -> getftime(b) - getftime(a)})
  if empty(l:snaps)
    echo 'Inkwell: no snapshots'
    return
  endif
  " Restore most recent
  let l:content = readfile(l:snaps[0])
  call setline(1, l:content)
  " Remove extra lines if restoring shorter content
  if line('$') > len(l:content)
    execute (len(l:content) + 1) . ',$delete _'
  endif
  echo 'Inkwell: restored snapshot — ' . fnamemodify(l:snaps[0], ':t:r')
endfunction

" ═══════════════════════════════════════════════════════
"  NIGHT SHIFT (time-based theme switching)
" ═══════════════════════════════════════════════════════

function! inkwell#nightshift() abort
  let l:hour = str2nr(strftime('%H'))
  if l:hour >= 20 || l:hour < 7
    " Night: use inkwell (dark void)
    silent! colorscheme inkwell
    echo 'Inkwell: night mode'
  elseif l:hour >= 7 && l:hour < 10
    " Morning: warm and gentle
    set background=dark
    silent! colorscheme seoul256
    echo 'Inkwell: morning mode'
  else
    " Day: your normal theme
    set background=dark
    silent! colorscheme seoul256
    echo 'Inkwell: day mode'
  endif
endfunction

function! inkwell#nightshift_auto() abort
  call inkwell#nightshift()
  " Check every 30 minutes
  if has('timers')
    call timer_start(1800000, {-> inkwell#nightshift()}, {'repeat': -1})
  endif
  echo 'Inkwell: night shift auto-enabled'
endfunction

" ═══════════════════════════════════════════════════════
"  FOCUS SCORE (distraction tracking)
" ═══════════════════════════════════════════════════════

let s:focus_tracking = 0
let s:focus_start = 0
let s:focus_insert_time = 0
let s:focus_normal_time = 0
let s:focus_last_mode = 'n'
let s:focus_last_switch = 0
let s:focus_switches = 0

function! inkwell#focus_score_start() abort
  let s:focus_tracking = 1
  let s:focus_start = localtime()
  let s:focus_insert_time = 0
  let s:focus_normal_time = 0
  let s:focus_last_mode = 'n'
  let s:focus_last_switch = localtime()
  let s:focus_switches = 0
  let s:focus_start_words = wordcount().words

  augroup inkwell_focus_score
    autocmd!
    autocmd InsertEnter * call s:focus_mode_switch('i')
    autocmd InsertLeave * call s:focus_mode_switch('n')
  augroup END
  echo 'Inkwell: focus tracking started'
endfunction

function! inkwell#focus_score_stop() abort
  " Record final mode time
  call s:focus_mode_switch('done')
  let s:focus_tracking = 0
  augroup inkwell_focus_score
    autocmd!
  augroup END

  let l:total_time = localtime() - s:focus_start
  if l:total_time < 1
    let l:total_time = 1
  endif
  let l:words_written = wordcount().words - s:focus_start_words
  let l:pct_insert = (s:focus_insert_time * 100) / l:total_time
  let l:wpm = l:words_written / (l:total_time / 60)

  " Score: 100 = perfect flow. Penalize for low insert %, high mode switches
  let l:score = l:pct_insert - (s:focus_switches / 2)
  if l:score < 0
    let l:score = 0
  endif
  if l:score > 100
    let l:score = 100
  endif

  let l:grade = 'F'
  if l:score >= 90
    let l:grade = 'A+'
  elseif l:score >= 80
    let l:grade = 'A'
  elseif l:score >= 70
    let l:grade = 'B'
  elseif l:score >= 60
    let l:grade = 'C'
  elseif l:score >= 50
    let l:grade = 'D'
  endif

  let l:display = [
    \ 'Inkwell — Focus Score',
    \ '',
    \ '  Duration:     ' . (l:total_time / 60) . 'm ' . (l:total_time % 60) . 's',
    \ '  Words written: ' . l:words_written,
    \ '  Words/min:    ' . l:wpm,
    \ '',
    \ '  Insert mode:  ' . l:pct_insert . '% of time',
    \ '  Mode switches: ' . s:focus_switches,
    \ '',
    \ '  FOCUS SCORE:  ' . l:score . '/100 (' . l:grade . ')',
    \ '',
    \ '  Tip: More time in insert mode = higher score.',
    \ '  Editing is fine, but aim for flow.',
    \ ]

  silent! pclose
  new
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  call setline(1, l:display)
  setlocal nomodifiable
  resize 16
endfunction

function! s:focus_mode_switch(new_mode) abort
  let l:now = localtime()
  let l:elapsed = l:now - s:focus_last_switch
  if s:focus_last_mode ==# 'i'
    let s:focus_insert_time += l:elapsed
  else
    let s:focus_normal_time += l:elapsed
  endif
  if a:new_mode !=# 'done'
    let s:focus_switches += 1
    let s:focus_last_mode = a:new_mode
    let s:focus_last_switch = l:now
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  RETRO CURSOR (phosphor glow blink)
" ═══════════════════════════════════════════════════════

function! inkwell#retro_cursor(color) abort
  let l:c = a:color
  if l:c ==# 'green'
    let l:hex = '#33ff66'
  elseif l:c ==# 'amber'
    let l:hex = '#ffb000'
  elseif l:c ==# 'cyan'
    let l:hex = '#61dafb'
  elseif l:c ==# 'white'
    let l:hex = '#c5c9c7'
  else
    let l:hex = l:c
  endif

  " Set cursor color via OSC 12
  if !has('gui_running')
    silent! execute "!printf '\\e]12;" . l:hex . "\\a'"
  endif

  " Blinking block cursor (slow blink = \e[1 q, blink = \e[0 q)
  let &t_SI = "\e[5 q"
  let &t_SR = "\e[3 q"
  let &t_EI = "\e[0 q"

  echo 'Inkwell: cursor set to ' . a:color
endfunction

" ═══════════════════════════════════════════════════════
"  WRITING PROMPTS (random creative triggers)
" ═══════════════════════════════════════════════════════

function! inkwell#prompt() abort
  let l:prompts = [
    \ 'Write about a door that should never be opened.',
    \ 'Describe a meal someone will never forget.',
    \ 'What does your character hear when everything goes silent?',
    \ 'Write the last paragraph of a story you haven''t written yet.',
    \ 'A stranger says exactly what your character needed to hear.',
    \ 'Describe a place you''ve been, but change one impossible detail.',
    \ 'Two people meet for the last time. Neither knows it.',
    \ 'Write about an object that outlives its owner.',
    \ 'What does your character lie about, and why?',
    \ 'Describe the moment just before everything changes.',
    \ 'Write a scene using only dialogue. No tags.',
    \ 'A letter that was never sent. What does it say?',
    \ 'Your character wakes up somewhere they don''t recognize.',
    \ 'Write about a promise that was impossible to keep.',
    \ 'Describe someone waiting for something that won''t come.',
    \ 'What does your character see in a photograph they wish they hadn''t found?',
    \ 'Write about the sound that reminds someone of home.',
    \ 'A confession made to the wrong person.',
    \ 'Describe the weather the day everything went wrong.',
    \ 'Your character finds a note in their own handwriting they don''t remember writing.',
    \ ]
  let l:idx = localtime() % len(l:prompts)
  echo ''
  echohl Title | echo '  WRITING PROMPT' | echohl None
  echo '  ' . l:prompts[l:idx]
  echo ''
endfunction

" ═══════════════════════════════════════════════════════
"  DARLINGS GRAVEYARD (save deleted text)
" ═══════════════════════════════════════════════════════

function! inkwell#darlings_save() abort range
  let l:file = expand('%:p')
  let l:graveyard = expand('~/.vim/inkwell_darlings/' . fnamemodify(l:file, ':t:r') . '.md')
  let l:grave_dir = fnamemodify(l:graveyard, ':h')
  if !isdirectory(l:grave_dir)
    call mkdir(l:grave_dir, 'p')
  endif

  " Get the selected/deleted text
  let l:lines = getline(a:firstline, a:lastline)

  " Build entry with timestamp
  let l:entry = ['', '---', '**Killed ' . strftime('%Y-%m-%d %H:%M') . '** (from line ' . a:firstline . '):', '']
  call extend(l:entry, l:lines)

  " Append to graveyard
  if filereadable(l:graveyard)
    let l:existing = readfile(l:graveyard)
  else
    let l:existing = ['# Darlings Graveyard — ' . fnamemodify(l:file, ':t'), '', 'Killed text lives here. Review before final draft.']
  endif
  call extend(l:existing, l:entry)
  call writefile(l:existing, l:graveyard)

  " Delete the lines from buffer
  execute a:firstline . ',' . a:lastline . 'delete _'

  echo 'Inkwell: ' . len(l:lines) . ' lines moved to graveyard'
endfunction

function! inkwell#darlings_view() abort
  let l:file = expand('%:p')
  let l:graveyard = expand('~/.vim/inkwell_darlings/' . fnamemodify(l:file, ':t:r') . '.md')
  if !filereadable(l:graveyard)
    echo 'Inkwell: graveyard is empty — nothing killed yet'
    return
  endif
  execute 'vsplit ' . fnameescape(l:graveyard)
  setlocal readonly nomodifiable
endfunction

" ═══════════════════════════════════════════════════════
"  AUTOCORRECT ENGINE
" ═══════════════════════════════════════════════════════

function! inkwell#autocorrect_on() abort
  let b:inkwell_autocorrect = 1

  " Common typos
  iab <buffer> teh the
  iab <buffer> hte the
  iab <buffer> taht that
  iab <buffer> adn and
  iab <buffer> nad and
  iab <buffer> ahve have
  iab <buffer> hvae have
  iab <buffer> waht what
  iab <buffer> htat that
  iab <buffer> jsut just
  iab <buffer> thn then
  iab <buffer> thne then
  iab <buffer> ther there
  iab <buffer> thier their
  iab <buffer> htey they
  iab <buffer> tehy they
  iab <buffer> tihs this
  iab <buffer> htis this
  iab <buffer> whcih which
  iab <buffer> wihch which
  iab <buffer> wich which
  iab <buffer> wiht with
  iab <buffer> iwth with
  iab <buffer> wtih with
  iab <buffer> whit with
  iab <buffer> form from
  iab <buffer> frome from
  iab <buffer> sicne since
  iab <buffer> snce since
  iab <buffer> becuase because
  iab <buffer> becasue because
  iab <buffer> beacuse because
  iab <buffer> becouse because
  iab <buffer> doesnt doesn't
  iab <buffer> dont don't
  iab <buffer> wont won't
  iab <buffer> cant can't
  iab <buffer> didnt didn't
  iab <buffer> isnt isn't
  iab <buffer> wasnt wasn't
  iab <buffer> hasnt hasn't
  iab <buffer> havent haven't
  iab <buffer> wouldnt wouldn't
  iab <buffer> shouldnt shouldn't
  iab <buffer> couldnt couldn't
  iab <buffer> im I'm
  iab <buffer> ive I've
  iab <buffer> id I'd
  iab <buffer> ill I'll
  iab <buffer> i I
  iab <buffer> alot a lot
  iab <buffer> alright all right
  iab <buffer> untill until
  iab <buffer> recieve receive
  iab <buffer> reciept receipt
  iab <buffer> occured occurred
  iab <buffer> occurence occurrence
  iab <buffer> seperate separate
  iab <buffer> definately definitely
  iab <buffer> definatly definitely
  iab <buffer> wierd weird
  iab <buffer> neccessary necessary
  iab <buffer> necesary necessary
  iab <buffer> accomodate accommodate
  iab <buffer> acheive achieve
  iab <buffer> aquire acquire
  iab <buffer> apparantly apparently
  iab <buffer> calender calendar
  iab <buffer> concious conscious
  iab <buffer> embarass embarrass
  iab <buffer> enviroment environment
  iab <buffer> goverment government
  iab <buffer> guarentee guarantee
  iab <buffer> independant independent
  iab <buffer> knowlege knowledge
  iab <buffer> manuever maneuver
  iab <buffer> millenium millennium
  iab <buffer> noticable noticeable
  iab <buffer> occassion occasion
  iab <buffer> parliment parliament
  iab <buffer> perseverence perseverance
  iab <buffer> posession possession
  iab <buffer> priviledge privilege
  iab <buffer> publically publicly
  iab <buffer> recomend recommend
  iab <buffer> refered referred
  iab <buffer> relevent relevant
  iab <buffer> rythm rhythm
  iab <buffer> sieze seize
  iab <buffer> supercede supersede
  iab <buffer> tommorow tomorrow
  iab <buffer> tommorrow tomorrow
  iab <buffer> tounge tongue
  iab <buffer> truely truly
  iab <buffer> tyrany tyranny
  iab <buffer> unecessary unnecessary
  iab <buffer> untill until
  iab <buffer> wether whether

  echo 'Inkwell: autocorrect on (' . 90 . '+ corrections loaded)'
endfunction

function! inkwell#autocorrect_off() abort
  let b:inkwell_autocorrect = 0
  " Clear all buffer-local abbreviations
  iabclear <buffer>
  echo 'Inkwell: autocorrect off'
endfunction

function! inkwell#autocorrect_toggle() abort
  if get(b:, 'inkwell_autocorrect', 0)
    call inkwell#autocorrect_off()
  else
    call inkwell#autocorrect_on()
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  SMART TYPOGRAPHY (curly quotes, em dashes, ellipses)
" ═══════════════════════════════════════════════════════

function! inkwell#smarttypo_on() abort
  let b:inkwell_smarttypo = 1

  " Em dash: -- becomes —
  iab <buffer> -- —

  " Ellipsis: ... becomes …
  iab <buffer> ... …

  " Smart double quotes: map " to open/close based on context
  inoremap <buffer> <expr> " <SID>smart_double_quote()

  " Smart single quotes / apostrophes
  inoremap <buffer> <expr> ' <SID>smart_single_quote()

  echo 'Inkwell: smart typography on (curly quotes, em dash, ellipsis)'
endfunction

function! inkwell#smarttypo_off() abort
  let b:inkwell_smarttypo = 0
  silent! iunmap <buffer> "
  silent! iunmap <buffer> '
  silent! iunab <buffer> --
  silent! iunab <buffer> ...
  echo 'Inkwell: smart typography off'
endfunction

function! inkwell#smarttypo_toggle() abort
  if get(b:, 'inkwell_smarttypo', 0)
    call inkwell#smarttypo_off()
  else
    call inkwell#smarttypo_on()
  endif
endfunction

function! s:smart_double_quote() abort
  let l:col = col('.')
  if l:col <= 1
    return "\u201c"
  endif
  let l:before = getline('.')[l:col - 2]
  " Open quote after space, newline, or at start of line
  if l:before =~# '[ \t(\[]' || l:col == 1
    return "\u201c"
  endif
  " Close quote otherwise
  return "\u201d"
endfunction

function! s:smart_single_quote() abort
  let l:col = col('.')
  if l:col <= 1
    return "\u2018"
  endif
  let l:before = getline('.')[l:col - 2]
  " Apostrophe inside a word (don't, won't, it's)
  if l:before =~# '[a-zA-Z]'
    return "\u2019"
  endif
  " Open quote after space
  if l:before =~# '[ \t(\[]'
    return "\u2018"
  endif
  " Default: closing/apostrophe
  return "\u2019"
endfunction

" ═══════════════════════════════════════════════════════
"  AUTO-CAPITALIZE SENTENCES
" ═══════════════════════════════════════════════════════

function! inkwell#autocap_on() abort
  let b:inkwell_autocap = 1
  augroup inkwell_autocap
    autocmd!
    autocmd InsertCharPre <buffer> call s:autocap_check()
  augroup END
  echo 'Inkwell: auto-capitalize on'
endfunction

function! inkwell#autocap_off() abort
  let b:inkwell_autocap = 0
  augroup inkwell_autocap
    autocmd!
  augroup END
  echo 'Inkwell: auto-capitalize off'
endfunction

function! inkwell#autocap_toggle() abort
  if get(b:, 'inkwell_autocap', 0)
    call inkwell#autocap_off()
  else
    call inkwell#autocap_on()
  endif
endfunction

function! s:autocap_check() abort
  " Only capitalize letters
  if v:char !~# '[a-z]'
    return
  endif

  let l:col = col('.')
  let l:line = getline('.')

  " Capitalize at very start of buffer
  if line('.') == 1 && l:col == 1
    let v:char = toupper(v:char)
    return
  endif

  " Get text before cursor on current line
  let l:before = l:col > 1 ? l:line[:l:col - 2] : ''

  " Capitalize after sentence-ending punctuation + space(s)
  if l:before =~# '[.!?]\s\+$'
    let v:char = toupper(v:char)
    return
  endif

  " Capitalize at start of new line after a blank line (new paragraph)
  if l:col == 1 && line('.') > 1 && getline(line('.') - 1) =~# '^\s*$'
    let v:char = toupper(v:char)
    return
  endif

  " Capitalize first word on a new line after sentence ender
  if l:col == 1 && line('.') > 1
    let l:prev = getline(line('.') - 1)
    if l:prev =~# '[.!?]\s*$'
      let v:char = toupper(v:char)
      return
    endif
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  AMBIENT WRITING SOUNDS (macOS)
" ═══════════════════════════════════════════════════════

let s:ambient_pid = 0
let s:ambient_type = ''

function! inkwell#ambient(sound) abort
  " Stop any existing ambient
  call inkwell#ambient_stop()

  let l:sound = a:sound
  let l:sounds_dir = expand('~/.vim/inkwell_sounds')

  " Check if we have sound files, if not offer to download
  if !isdirectory(l:sounds_dir)
    call mkdir(l:sounds_dir, 'p')
  endif

  " Use macOS system sounds or generate with sox if available
  if l:sound ==# 'rain'
    " Generate rain noise with sox (white noise + lowpass filter)
    let l:cmd = 'play -q -n synth brownnoise band -n 500 499 tremolo 0.1 30 gain -10 repeat - &'
  elseif l:sound ==# 'cafe'
    " Pink noise sounds like murmuring
    let l:cmd = 'play -q -n synth pinknoise band -n 800 200 tremolo 0.3 15 gain -15 repeat - &'
  elseif l:sound ==# 'fire'
    " Crackling fire-like sound
    let l:cmd = 'play -q -n synth brownnoise band -n 2500 1000 tremolo 20 50 gain -12 repeat - &'
  elseif l:sound ==# 'white'
    let l:cmd = 'play -q -n synth whitenoise gain -20 repeat - &'
  elseif l:sound ==# 'off' || l:sound ==# 'stop'
    echo 'Inkwell: ambient stopped'
    return
  else
    echo 'Inkwell: sounds: rain, cafe, fire, white, off'
    return
  endif

  " Check if sox/play is available
  if !executable('play')
    echo 'Inkwell: ambient sounds need sox. Install: brew install sox'
    return
  endif

  let s:ambient_type = l:sound
  silent execute '!' . l:cmd
  let s:ambient_pid = systemlist('pgrep -n play')[0]
  echo 'Inkwell: ambient ' . l:sound . ' playing (use :Ambient off to stop)'
endfunction

function! inkwell#ambient_stop() abort
  if s:ambient_pid > 0
    silent execute '!kill ' . s:ambient_pid . ' 2>/dev/null'
    let s:ambient_pid = 0
    let s:ambient_type = ''
  endif
  " Kill any stray play processes from us
  silent execute '!pkill -f "play.*synth" 2>/dev/null'
endfunction

" ═══════════════════════════════════════════════════════
"  PROSE LINTING (highlight weak writing in-buffer)
" ═══════════════════════════════════════════════════════

function! inkwell#lint_on() abort
  let b:inkwell_lint = 1

  " Define highlight groups
  hi InkwellAdverb ctermfg=179 cterm=underline        " amber
  hi InkwellPassive ctermfg=204 cterm=underline       " soft pink
  hi InkwellWeasel ctermfg=117 cterm=underline        " ice blue
  hi InkwellFiller ctermfg=183 cterm=italic           " lavender

  let b:inkwell_lint_matches = []

  " Adverbs (words ending in -ly, with common exceptions)
  let l:id = matchadd('InkwellAdverb', '\c\<\w\+ly\>', 12)
  call add(b:inkwell_lint_matches, l:id)

  " Passive voice indicators
  let l:passive = '\c\<\(was\|were\|been\|being\|is\|are\|am\)\s\+\w\+ed\>'
  let l:id = matchadd('InkwellPassive', l:passive, 12)
  call add(b:inkwell_lint_matches, l:id)

  " Weasel words
  let l:weasel = '\c\<\(very\|really\|quite\|rather\|somewhat\|basically\|actually\|literally\|simply\|just\|perhaps\|maybe\|stuff\|things\|somehow\|almost\|nearly\|practically\)\>'
  let l:id = matchadd('InkwellWeasel', l:weasel, 12)
  call add(b:inkwell_lint_matches, l:id)

  " Filler phrases
  let l:filler = '\c\<\(in order to\|the fact that\|it is\s\+\w\+\s\+that\|there is\|there are\|begin to\|start to\|in terms of\|with regard to\|as a matter of fact\|at the end of the day\|when all is said and done\)\>'
  let l:id = matchadd('InkwellFiller', l:filler, 12)
  call add(b:inkwell_lint_matches, l:id)

  echo 'Inkwell: prose lint on (adverbs=yellow  passive=red  weasel=blue  filler=gray)'
endfunction

function! inkwell#lint_off() abort
  let b:inkwell_lint = 0
  if exists('b:inkwell_lint_matches')
    for l:id in b:inkwell_lint_matches
      silent! call matchdelete(l:id)
    endfor
    let b:inkwell_lint_matches = []
  endif
  echo 'Inkwell: prose lint off'
endfunction

function! inkwell#lint_toggle() abort
  if get(b:, 'inkwell_lint', 0)
    call inkwell#lint_off()
  else
    call inkwell#lint_on()
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  MANUSCRIPT EXPORT (strip markdown to clean text)
" ═══════════════════════════════════════════════════════

function! inkwell#export(format) abort
  let l:content = getline(1, '$')
  let l:output = []
  let l:in_code = 0

  for l:line in l:content
    " Skip code blocks
    if l:line =~# '^```'
      let l:in_code = !l:in_code
      continue
    endif
    if l:in_code
      continue
    endif

    " Strip markdown headings to plain text (keep the text)
    let l:line = substitute(l:line, '^#\+\s*', '', '')

    " Strip bold/italic markers
    let l:line = substitute(l:line, '\*\*\*\(.\{-}\)\*\*\*', '\1', 'g')
    let l:line = substitute(l:line, '\*\*\(.\{-}\)\*\*', '\1', 'g')
    let l:line = substitute(l:line, '\*\(.\{-}\)\*', '\1', 'g')
    let l:line = substitute(l:line, '___\(.\{-}\)___', '\1', 'g')
    let l:line = substitute(l:line, '__\(.\{-}\)__', '\1', 'g')
    let l:line = substitute(l:line, '_\(.\{-}\)_', '\1', 'g')

    " Strip inline code
    let l:line = substitute(l:line, '`\(.\{-}\)`', '\1', 'g')

    " Strip links: [text](url) -> text
    let l:line = substitute(l:line, '\[\(.\{-}\)\]([^)]*)', '\1', 'g')

    " Strip images
    let l:line = substitute(l:line, '!\[\(.\{-}\)\]([^)]*)', '', 'g')

    " Strip horizontal rules
    if l:line =~# '^\s*[-*_]\{3,}\s*$'
      call add(l:output, '')
      continue
    endif

    " Convert list markers to plain text
    let l:line = substitute(l:line, '^\s*[-*+]\s\+', '', '')
    let l:line = substitute(l:line, '^\s*\d\+\.\s\+', '', '')

    call add(l:output, l:line)
  endfor

  " Write export
  let l:src = expand('%:p')
  let l:ext = a:format ==# 'txt' ? '.txt' : '.clean.md'
  let l:dest = fnamemodify(l:src, ':r') . l:ext
  call writefile(l:output, l:dest)

  let l:wc = 0
  for l:line in l:output
    let l:wc += len(split(l:line))
  endfor

  echo 'Inkwell: exported to ' . fnamemodify(l:dest, ':t') . ' (' . l:wc . ' words)'
endfunction

" ═══════════════════════════════════════════════════════
"  SENTENCE HEATMAP (color sentences by length)
" ═══════════════════════════════════════════════════════

function! inkwell#heatmap_on() abort
  let b:inkwell_heatmap = 1

  " Define heat colors: short=cool, long=hot
  hi InkwellHeatShort   ctermfg=150                    " mint green
  hi InkwellHeatMedium  ctermfg=248                    " silver (normal)
  hi InkwellHeatLong    ctermfg=179                    " amber
  hi InkwellHeatTooLong ctermfg=204 cterm=bold         " soft pink

  call s:heatmap_update()

  augroup inkwell_heatmap
    autocmd!
    autocmd CursorHold,InsertLeave <buffer> call s:heatmap_update()
  augroup END
  echo 'Inkwell: heatmap on (green=short  white=medium  yellow=long  red=too long)'
endfunction

function! inkwell#heatmap_off() abort
  let b:inkwell_heatmap = 0
  if exists('b:inkwell_heat_matches')
    for l:id in b:inkwell_heat_matches
      silent! call matchdelete(l:id)
    endfor
  endif
  let b:inkwell_heat_matches = []
  augroup inkwell_heatmap
    autocmd!
  augroup END
  syntax on
  echo 'Inkwell: heatmap off'
endfunction

function! inkwell#heatmap_toggle() abort
  if get(b:, 'inkwell_heatmap', 0)
    call inkwell#heatmap_off()
  else
    call inkwell#heatmap_on()
  endif
endfunction

function! s:heatmap_update() abort
  " Clear old matches
  if exists('b:inkwell_heat_matches')
    for l:id in b:inkwell_heat_matches
      silent! call matchdelete(l:id)
    endfor
  endif
  let b:inkwell_heat_matches = []

  " Parse all sentences with their line positions
  let l:lnum = 1
  let l:last = line('$')
  while l:lnum <= l:last
    let l:line = getline(l:lnum)
    " Skip blank lines and headings
    if l:line =~# '^\s*$' || l:line =~# '^#'
      let l:lnum += 1
      continue
    endif

    " Split line into sentences at . ! ?
    let l:sentences = split(l:line, '\([.!?]\)\zs\s*')
    let l:col = 1
    for l:sent in l:sentences
      let l:wc = len(split(l:sent))
      if l:wc == 0
        let l:col += len(l:sent) + 1
        continue
      endif

      " Choose color based on word count
      if l:wc <= 8
        let l:group = 'InkwellHeatShort'
      elseif l:wc <= 20
        let l:group = 'InkwellHeatMedium'
      elseif l:wc <= 35
        let l:group = 'InkwellHeatLong'
      else
        let l:group = 'InkwellHeatTooLong'
      endif

      " Highlight this sentence
      let l:pattern = '\%' . l:lnum . 'l\%' . l:col . 'c.\{' . len(l:sent) . '}'
      let l:id = matchadd(l:group, l:pattern, 11)
      call add(b:inkwell_heat_matches, l:id)
      let l:col += len(l:sent) + 1
    endfor
    let l:lnum += 1
  endwhile
endfunction

" ═══════════════════════════════════════════════════════
"  REPEATED SENTENCE STARTERS
" ═══════════════════════════════════════════════════════

function! inkwell#starters() abort
  hi InkwellRepeat ctermfg=204 cterm=bold,underline    " soft pink

  let b:inkwell_starter_matches = []
  let l:prev_words = []
  let l:lnum = 1
  let l:last = line('$')
  let l:flagged = 0

  while l:lnum <= l:last
    let l:line = getline(l:lnum)

    " Skip blanks, headings
    if l:line =~# '^\s*$' || l:line =~# '^#'
      let l:prev_words = []
      let l:lnum += 1
      continue
    endif

    " Get first word
    let l:first = tolower(matchstr(l:line, '^\s*\zs\w\+'))
    if empty(l:first)
      let l:lnum += 1
      continue
    endif

    call add(l:prev_words, [l:first, l:lnum])

    " Check for 3+ consecutive same starters
    if len(l:prev_words) >= 3
      let l:last3 = l:prev_words[-3:]
      if l:last3[0][0] ==# l:last3[1][0] && l:last3[1][0] ==# l:last3[2][0]
        for [l:w, l:ln] in l:last3
          let l:id = matchadd('InkwellRepeat', '\%' . l:ln . 'l^\s*\zs\w\+', 15)
          call add(b:inkwell_starter_matches, l:id)
        endfor
        let l:flagged += 1
      endif
    endif

    let l:lnum += 1
  endwhile

  if l:flagged == 0
    echo 'Inkwell: no repeated starters found — nice variety!'
  else
    echo 'Inkwell: ' . l:flagged . ' repeated starter patterns found (red = fix these)'
  endif
endfunction

function! inkwell#starters_clear() abort
  if exists('b:inkwell_starter_matches')
    for l:id in b:inkwell_starter_matches
      silent! call matchdelete(l:id)
    endfor
    let b:inkwell_starter_matches = []
  endif
  echo 'Inkwell: starter highlights cleared'
endfunction

" ═══════════════════════════════════════════════════════
"  CLICHE DETECTOR
" ═══════════════════════════════════════════════════════

function! inkwell#cliche() abort
  hi InkwellCliche ctermfg=179 cterm=underline          " amber

  let l:cliches = [
    \ 'at the end of the day', 'when all is said and done',
    \ 'it is what it is', 'think outside the box',
    \ 'low-hanging fruit', 'at this point in time',
    \ 'few and far between', 'in the nick of time',
    \ 'a needle in a haystack', 'better late than never',
    \ 'bite the bullet', 'break the ice',
    \ 'burning the midnight oil', 'cold as ice',
    \ 'cool as a cucumber', 'crystal clear',
    \ 'dead as a doornail', 'easy as pie',
    \ 'face the music', 'fit as a fiddle',
    \ 'go the extra mile', 'heart of gold',
    \ 'hit the nail on the head', 'in a nutshell',
    \ 'in the blink of an eye', 'keep your eyes peeled',
    \ 'last but not least', 'leave no stone unturned',
    \ 'let the cat out of the bag', 'light at the end of the tunnel',
    \ 'once in a blue moon', 'on thin ice',
    \ 'piece of cake', 'read between the lines',
    \ 'raining cats and dogs', 'scared to death',
    \ 'see eye to eye', 'sick and tired',
    \ 'the apple of my eye', 'the best of both worlds',
    \ 'the tip of the iceberg', 'time will tell',
    \ 'too little too late', 'under the weather',
    \ 'water under the bridge', 'writing on the wall',
    \ 'a dark and stormy night', 'butterflies in my stomach',
    \ 'sent shivers down his spine', 'sent shivers down her spine',
    \ 'blood ran cold', 'eyes widened',
    \ 'breath she didn''t know she was holding',
    \ 'breath he didn''t know he was holding',
    \ 'tears streamed down', 'let out a breath',
    \ 'heart skipped a beat', 'pit of my stomach',
    \ 'pit of his stomach', 'pit of her stomach',
    \ 'a wave of relief', 'a wave of nausea',
    \ 'knuckles turned white', 'jaw dropped',
    \ 'rolled his eyes', 'rolled her eyes',
    \ 'heaved a sigh', 'clenched his jaw',
    \ 'clenched her jaw', 'raised an eyebrow',
    \ 'all hell broke loose', 'in the dead of night',
    \ 'deafening silence', 'piercing scream',
    \ ]

  let b:inkwell_cliche_matches = []
  let l:found = 0
  for l:c in l:cliches
    let l:pattern = '\c' . substitute(l:c, ' ', '\\_s\\+', 'g')
    let l:count = 0
    let l:lnum = 1
    while search(l:pattern, 'W') > 0
      let l:count += 1
      if l:count > 50
        break
      endif
    endwhile
    call cursor(1, 1)
    if l:count > 0
      let l:id = matchadd('InkwellCliche', l:pattern, 13)
      call add(b:inkwell_cliche_matches, l:id)
      let l:found += l:count
    endif
  endfor

  if l:found == 0
    echo 'Inkwell: no cliches found — your prose is fresh!'
  else
    echo 'Inkwell: ' . l:found . ' cliches found (yellow wavy underline)'
  endif
endfunction

function! inkwell#cliche_clear() abort
  if exists('b:inkwell_cliche_matches')
    for l:id in b:inkwell_cliche_matches
      silent! call matchdelete(l:id)
    endfor
    let b:inkwell_cliche_matches = []
  endif
  echo 'Inkwell: cliche highlights cleared'
endfunction

" ═══════════════════════════════════════════════════════
"  KEYSTROKE TYPEWRITER SOUNDS (macOS)
" ═══════════════════════════════════════════════════════

function! inkwell#sounds_on() abort
  let b:inkwell_sounds = 1

  " Use macOS system sounds for keystrokes
  augroup inkwell_sounds
    autocmd!
    autocmd InsertCharPre <buffer> call s:play_keystroke()
    autocmd InsertLeave <buffer> call s:play_ding()
  augroup END
  echo 'Inkwell: typewriter sounds on'
endfunction

function! inkwell#sounds_off() abort
  let b:inkwell_sounds = 0
  augroup inkwell_sounds
    autocmd!
  augroup END
  echo 'Inkwell: typewriter sounds off'
endfunction

function! inkwell#sounds_toggle() abort
  if get(b:, 'inkwell_sounds', 0)
    call inkwell#sounds_off()
  else
    call inkwell#sounds_on()
  endif
endfunction

function! s:play_keystroke() abort
  " Use Tink sound (short, subtle click)
  if has('timers')
    call timer_start(0, {-> system('afplay /System/Library/Sounds/Tink.aiff -v 0.15 &')})
  endif
endfunction

function! s:play_ding() abort
  " Subtle ding when leaving insert mode
  if has('timers')
    call timer_start(0, {-> system('afplay /System/Library/Sounds/Pop.aiff -v 0.1 &')})
  endif
endfunction

" Return sound — satisfying "ding" when hitting enter
function! s:play_return() abort
  if has('timers')
    call timer_start(0, {-> system('afplay /System/Library/Sounds/Bottle.aiff -v 0.08 &')})
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  PROSE RHYTHM GRAPH (ASCII sentence length visualization)
" ═══════════════════════════════════════════════════════

function! inkwell#rhythm() abort
  let l:text = join(getline(1, '$'), ' ')
  " Strip markdown
  let l:text = substitute(l:text, '#\+\|[*_`\[\]()!]', ' ', 'g')

  " Split into sentences
  let l:sentences = split(l:text, '[.!?]\zs\s\+')
  if len(l:sentences) < 3
    echo 'Inkwell: need at least 3 sentences for rhythm analysis'
    return
  endif

  let l:lengths = []
  for l:s in l:sentences
    let l:wc = len(split(l:s))
    if l:wc > 0
      call add(l:lengths, l:wc)
    endif
  endfor

  " Find max for scaling
  let l:max = 1
  for l:len in l:lengths
    if l:len > l:max
      let l:max = l:len
    endif
  endfor

  " Build ASCII graph
  let l:bar_max = 50
  let l:display = ['Inkwell — Prose Rhythm', '']
  let l:display += ['  Each bar = one sentence. Good prose varies sentence length.', '']

  let l:i = 1
  let l:total = 0
  let l:variance_sum = 0
  for l:len in l:lengths
    let l:total += l:len
    let l:bar_len = (l:len * l:bar_max) / l:max
    if l:bar_len < 1
      let l:bar_len = 1
    endif

    " Color coding in the bar character
    if l:len <= 8
      let l:char = '-'
    elseif l:len <= 20
      let l:char = '='
    elseif l:len <= 35
      let l:char = '#'
    else
      let l:char = '!'
    endif

    let l:bar = repeat(l:char, l:bar_len)
    call add(l:display, printf('%3d. %3dw |%s', l:i, l:len, l:bar))
    let l:i += 1
  endfor

  " Calculate variation score
  let l:avg = l:total / len(l:lengths)
  for l:len in l:lengths
    let l:diff = l:len - l:avg
    let l:variance_sum += l:diff * l:diff
  endfor
  let l:std_dev = float2nr(sqrt(str2float(string(l:variance_sum / len(l:lengths)))))

  " Rate the rhythm
  let l:rating = 'Monotonous'
  if l:std_dev >= 12
    let l:rating = 'Excellent variety!'
  elseif l:std_dev >= 8
    let l:rating = 'Good variety'
  elseif l:std_dev >= 5
    let l:rating = 'Decent — could use more variation'
  elseif l:std_dev >= 3
    let l:rating = 'Flat — vary your sentence lengths'
  endif

  call add(l:display, '')
  call add(l:display, '  Legend: - short(1-8)  = medium(9-20)  # long(21-35)  ! very long(36+)')
  call add(l:display, '')
  call add(l:display, printf('  Sentences: %d   Avg length: %dw   Std dev: %d', len(l:lengths), l:avg, l:std_dev))
  call add(l:display, '  Rhythm: ' . l:rating)
  call add(l:display, '')
  call add(l:display, '  Gary Provost: "This sentence has five words. Here are five more words.')
  call add(l:display, '  Five-word sentences are fine. But several together become monotonous."')

  " Open in scratch buffer
  silent! pclose
  new
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  call setline(1, l:display)
  setlocal nomodifiable
  execute 'resize ' . min([len(l:display) + 2, 40])
endfunction

" ═══════════════════════════════════════════════════════
"  AUTO-MILESTONE SNAPSHOTS (auto-save every N words)
" ═══════════════════════════════════════════════════════

let s:milestone_last_count = 0
let s:milestone_interval = 500

function! inkwell#milestone_on(...) abort
  let s:milestone_interval = a:0 > 0 ? str2nr(a:1) : 500
  let s:milestone_last_count = wordcount().words

  augroup inkwell_milestone
    autocmd!
    autocmd CursorHold <buffer> call s:milestone_check()
    autocmd InsertLeave <buffer> call s:milestone_check()
  augroup END
  echo 'Inkwell: auto-snapshot every ' . s:milestone_interval . ' words'
endfunction

function! inkwell#milestone_off() abort
  augroup inkwell_milestone
    autocmd!
  augroup END
  echo 'Inkwell: auto-snapshot off'
endfunction

function! s:milestone_check() abort
  let l:current = wordcount().words
  let l:written = l:current - s:milestone_last_count
  if l:written >= s:milestone_interval
    let s:milestone_last_count = l:current
    let l:name = 'milestone_' . l:current . 'w'
    call inkwell#snapshot_save(l:name)
    echohl MoreMsg | echo 'Inkwell: milestone snapshot at ' . l:current . ' words!' | echohl None
  endif
endfunction

" ═══════════════════════════════════════════════════════
"  DIALOGUE BALANCE TRACKER
" ═══════════════════════════════════════════════════════

function! inkwell#dialogue() abort
  let l:dialogue_words = 0
  let l:narration_words = 0
  let l:dialogue_lines = 0
  let l:narration_lines = 0
  let l:in_dialogue = 0
  let l:speakers = {}

  let l:lnum = 1
  let l:last = line('$')
  while l:lnum <= l:last
    let l:line = getline(l:lnum)

    " Skip blank lines and headings
    if l:line =~# '^\s*$' || l:line =~# '^#'
      let l:lnum += 1
      continue
    endif

    let l:wc = len(split(l:line))

    " Detect dialogue (lines with quotes)
    if l:line =~# '"[^"]*"' || l:line =~# "\u201c[^\u201d]*\u201d"
      let l:dialogue_words += l:wc
      let l:dialogue_lines += 1

      " Try to detect speaker (word before "said", "asked", etc.)
      let l:speaker = matchstr(l:line, '\<\([A-Z][a-z]\+\)\ze\s\+\(said\|asked\|replied\|whispered\|shouted\|muttered\|called\|yelled\|answered\|added\|continued\|explained\|insisted\|suggested\|demanded\)')
      if !empty(l:speaker)
        let l:speakers[l:speaker] = get(l:speakers, l:speaker, 0) + 1
      endif
    else
      let l:narration_words += l:wc
      let l:narration_lines += 1
    endif

    let l:lnum += 1
  endwhile

  let l:total = l:dialogue_words + l:narration_words
  if l:total == 0
    echo 'Inkwell: no text to analyze'
    return
  endif

  let l:d_pct = (l:dialogue_words * 100) / l:total
  let l:n_pct = 100 - l:d_pct

  " Build visual balance bar
  let l:bar_len = 40
  let l:d_bar = (l:d_pct * l:bar_len) / 100
  let l:n_bar = l:bar_len - l:d_bar
  let l:bar = repeat('D', l:d_bar) . repeat('N', l:n_bar)

  " Rate the balance
  let l:rating = 'Well balanced'
  if l:d_pct > 70
    let l:rating = 'Dialogue-heavy — consider adding narration/description'
  elseif l:d_pct > 55
    let l:rating = 'Dialogue-forward (thriller/romance pace)'
  elseif l:d_pct < 15
    let l:rating = 'Very narration-heavy — consider adding dialogue'
  elseif l:d_pct < 30
    let l:rating = 'Narration-forward (literary fiction pace)'
  endif

  let l:display = [
    \ 'Inkwell — Dialogue Balance',
    \ '',
    \ printf('  Dialogue:  %5dw (%d%%)', l:dialogue_words, l:d_pct),
    \ printf('  Narration: %5dw (%d%%)', l:narration_words, l:n_pct),
    \ '',
    \ '  [' . l:bar . ']',
    \ '   D=dialogue  N=narration',
    \ '',
    \ '  ' . l:rating,
    \ ]

  " Show speakers if found
  if !empty(l:speakers)
    call add(l:display, '')
    call add(l:display, '  Speakers detected:')
    let l:sorted_speakers = sort(items(l:speakers), {a, b -> b[1] - a[1]})
    for [l:name, l:count] in l:sorted_speakers
      call add(l:display, printf('    %-15s %d dialogue tags', l:name, l:count))
    endfor
  endif

  silent! pclose
  new
  setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
  call setline(1, l:display)
  setlocal nomodifiable
  execute 'resize ' . min([len(l:display) + 2, 25])
endfunction

" ═══════════════════════════════════════════════════════
"  SMART THESAURUS (inline word alternatives)
" ═══════════════════════════════════════════════════════

function! inkwell#thesaurus() abort
  let l:word = expand('<cword>')
  if empty(l:word)
    echo 'Inkwell: cursor not on a word'
    return
  endif

  " Check if thesaurus file exists
  let l:thes_file = expand('~/.vim/thesaurus.txt')
  if filereadable(l:thes_file)
    " Search thesaurus file (Moby Thesaurus format: word,syn1,syn2,...)
    let l:results = systemlist('grep -i "^' . l:word . '," ' . shellescape(l:thes_file))
    if !empty(l:results)
      let l:syns = split(l:results[0], ',')[1:20]
      echo 'Thesaurus: ' . join(l:syns, ', ')
      return
    endif
  endif

  " Fallback: use dict/wn if available
  if executable('wn')
    let l:result = systemlist('wn ' . shellescape(l:word) . ' -synsn -synsv -synsa -synsr 2>/dev/null')
    let l:syns = []
    for l:line in l:result
      if l:line =~# '=>'
        let l:words = matchstr(l:line, '=>\s*\zs.*')
        call extend(l:syns, split(l:words, ',\s*'))
      endif
    endfor
    if !empty(l:syns)
      echo 'Thesaurus (' . l:word . '): ' . join(l:syns[:14], ', ')
      return
    endif
  endif

  " Last fallback: built-in common synonyms
  let l:common = {
    \ 'said': ['stated', 'replied', 'whispered', 'muttered', 'declared', 'remarked', 'mentioned', 'noted'],
    \ 'walked': ['strolled', 'strode', 'shuffled', 'ambled', 'trudged', 'marched', 'paced', 'wandered'],
    \ 'looked': ['gazed', 'glanced', 'stared', 'peered', 'observed', 'watched', 'examined', 'studied'],
    \ 'big': ['large', 'enormous', 'vast', 'immense', 'massive', 'substantial', 'considerable', 'grand'],
    \ 'small': ['tiny', 'little', 'minute', 'diminutive', 'compact', 'slight', 'modest', 'minor'],
    \ 'good': ['excellent', 'fine', 'superb', 'splendid', 'admirable', 'commendable', 'worthy', 'decent'],
    \ 'bad': ['terrible', 'awful', 'dreadful', 'poor', 'inferior', 'lousy', 'wretched', 'atrocious'],
    \ 'happy': ['joyful', 'elated', 'content', 'pleased', 'delighted', 'cheerful', 'glad', 'thrilled'],
    \ 'sad': ['sorrowful', 'melancholy', 'gloomy', 'dejected', 'despondent', 'forlorn', 'somber', 'mournful'],
    \ 'fast': ['quick', 'rapid', 'swift', 'speedy', 'brisk', 'hasty', 'fleet', 'nimble'],
    \ 'slow': ['sluggish', 'unhurried', 'leisurely', 'gradual', 'languid', 'plodding', 'deliberate', 'measured'],
    \ 'old': ['ancient', 'aged', 'elderly', 'vintage', 'antique', 'weathered', 'seasoned', 'venerable'],
    \ 'new': ['fresh', 'novel', 'recent', 'modern', 'original', 'innovative', 'contemporary', 'current'],
    \ 'beautiful': ['gorgeous', 'stunning', 'lovely', 'elegant', 'exquisite', 'radiant', 'magnificent', 'striking'],
    \ 'dark': ['dim', 'shadowy', 'murky', 'gloomy', 'dusky', 'somber', 'unlit', 'pitch-black'],
    \ 'light': ['bright', 'luminous', 'radiant', 'gleaming', 'glowing', 'brilliant', 'shining', 'vivid'],
    \ 'cold': ['frigid', 'chilly', 'icy', 'freezing', 'frosty', 'bitter', 'brisk', 'raw'],
    \ 'hot': ['scorching', 'sweltering', 'blazing', 'boiling', 'searing', 'blistering', 'fiery', 'torrid'],
    \ 'angry': ['furious', 'irate', 'enraged', 'livid', 'incensed', 'indignant', 'wrathful', 'seething'],
    \ 'scared': ['frightened', 'terrified', 'alarmed', 'panicked', 'petrified', 'startled', 'anxious', 'uneasy'],
    \ 'quiet': ['silent', 'hushed', 'still', 'muted', 'soft', 'subdued', 'soundless', 'peaceful'],
    \ 'loud': ['noisy', 'booming', 'thunderous', 'deafening', 'blaring', 'roaring', 'resounding', 'piercing'],
    \ 'think': ['consider', 'ponder', 'contemplate', 'reflect', 'deliberate', 'muse', 'reason', 'mull'],
    \ 'want': ['desire', 'crave', 'wish', 'yearn', 'long', 'covet', 'need', 'seek'],
    \ 'important': ['crucial', 'vital', 'essential', 'significant', 'critical', 'paramount', 'key', 'pivotal'],
    \ 'interesting': ['fascinating', 'compelling', 'engaging', 'intriguing', 'captivating', 'absorbing', 'riveting', 'stimulating'],
    \ }

  let l:lower = tolower(l:word)
  if has_key(l:common, l:lower)
    echo 'Thesaurus (' . l:word . '): ' . join(l:common[l:lower], ', ')
  else
    echo 'Inkwell: no synonyms found for "' . l:word . '" — try :set thesaurus+=~/.vim/thesaurus.txt'
  endif
endfunction
