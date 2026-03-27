" inkwell.vim — prose writing environment for vim

if exists('g:loaded_inkwell') || &compatible
  finish
endif
let g:loaded_inkwell = 1

let s:save_cpo = &cpoptions
set cpoptions&vim

" ── Config ──────────────────────────────────────────────
if !exists('g:inkwell_text_width')    | let g:inkwell_text_width = 80       | endif
if !exists('g:inkwell_notes_dir')     | let g:inkwell_notes_dir = '~/novel/notes' | endif
if !exists('g:inkwell_restore_session') | let g:inkwell_restore_session = 1  | endif
if !exists('g:inkwell_void_on_start') | let g:inkwell_void_on_start = 0     | endif
if !exists('g:inkwell_colorscheme')   | let g:inkwell_colorscheme = 'inkwell' | endif
if !exists('g:inkwell_wpm')          | let g:inkwell_wpm = 200             | endif
if !exists('g:inkwell_autosave_interval') | let g:inkwell_autosave_interval = 60 | endif
if !exists('g:inkwell_goal')         | let g:inkwell_goal = 0              | endif
if !exists('g:inkwell_goal_start')   | let g:inkwell_goal_start = 0        | endif

" ── Commands ──────────────────────────────────────────
" All user-facing commands start with uppercase, 3+ chars, no builtin conflicts

" Core
command! Void          call inkwell#void_toggle()
command! -nargs=1 Wid  call inkwell#width(<q-args>)
command! Wgit          call inkwell#git_push()
command! Wpull         call inkwell#git_pull()
command! Daily         call inkwell#daily()
command! Spacing       call inkwell#spacing_toggle()

" Flow
command! Focus         call inkwell#focus_toggle()
command! Hway          call inkwell#hemingway_toggle()
command! Autosave      call inkwell#autosave_toggle()

" Goals
command! -nargs=1 Goal call inkwell#goal_set(<q-args>)
command! -nargs=? Sprint call inkwell#sprint_start(<q-args>)
command! Sstop         call inkwell#sprint_stop()

" Navigation
command! Heads         call inkwell#heading_list()
command! Folding       call inkwell#fold_enable()
command! Secs          call inkwell#section_counts()

" Analysis
command! Freq          call inkwell#wordfreq()
command! Over          call inkwell#wordfreq_highlight()
command! Oclear        call inkwell#wordfreq_clear()
command! Readable      call inkwell#readability()
command! Heat          call inkwell#heatmap_toggle()
command! Starts        call inkwell#starters()
command! Cliche        call inkwell#cliche()
command! Rhythm        call inkwell#rhythm()
command! Dial          call inkwell#dialogue()
command! Lint          call inkwell#lint_toggle()

" Writing polish
command! Cor           call inkwell#autocorrect_toggle()
command! Squote        call inkwell#smarttypo_toggle()
command! Acap          call inkwell#autocap_toggle()
command! -nargs=1 Cur  call inkwell#retro_cursor(<q-args>)

" Utility
command! Rec           call inkwell#recent_list()
command! Stats         call inkwell#stats_show()
command! Pad           call inkwell#scratch()
command! -nargs=+ Jot  call inkwell#jot(<q-args>)
command! Idea          call inkwell#prompt()
command! Thes          call inkwell#thesaurus()

" Sound
command! -nargs=1 Amb  call inkwell#ambient(<q-args>)
command! Tick          call inkwell#sounds_toggle()

" Versioning
command! -nargs=? Snap call inkwell#snapshot_save(<q-args>)
command! Snaps         call inkwell#snapshot_list()

" Graveyard
command! -range Kill   <line1>,<line2>call inkwell#darlings_save()
command! Dead          call inkwell#darlings_view()

" Focus score
command! Fgo           call inkwell#focus_score_start()
command! Fend          call inkwell#focus_score_stop()

" Night shift
command! Night         call inkwell#nightshift()

" Export
command! Export        call inkwell#export('txt')

" Milestone
command! -nargs=? Mile call inkwell#milestone_on(<q-args>)

" ── Mappings ──────────────────────────────────────────
" Core
nnoremap <silent> <leader>v  :Void<CR>
nnoremap <silent> <leader>g  :Wgit<CR>
nnoremap <silent> <leader>d  :Daily<CR>
nnoremap <silent> <leader>]  :Wid +<CR>
nnoremap <silent> <leader>[  :Wid -<CR>
nnoremap <silent> <leader>e  :Spacing<CR>

" Flow
nnoremap <silent> <leader>f  :Focus<CR>
nnoremap <silent> <leader>H  :Hway<CR>

" Nav
nnoremap <silent> ]]         :call inkwell#heading_next()<CR>
nnoremap <silent> [[         :call inkwell#heading_prev()<CR>
nnoremap <silent> <leader>o  :Heads<CR>
nnoremap <silent> <leader>c  :Secs<CR>

" Spell
nnoremap <silent> <leader>n  ]s
nnoremap <silent> <leader>p  [s
nnoremap <silent> <leader>s  z=

" Analysis
nnoremap <silent> <leader>q  :Freq<CR>
nnoremap <silent> <leader>Q  :Over<CR>
nnoremap <silent> <leader>R  :Readable<CR>
nnoremap <silent> <leader>h  :Heat<CR>
nnoremap <silent> <leader>y  :Rhythm<CR>
nnoremap <silent> <leader>D  :Dial<CR>
nnoremap <silent> <leader>C  :Cliche<CR>
nnoremap <silent> <leader>W  :Starts<CR>

" Polish
nnoremap <silent> <leader>a  :Cor<CR>
nnoremap <silent> <leader>T  :Squote<CR>
nnoremap <silent> <leader>L  :Lint<CR>
nnoremap <silent> <leader>E  :Export<CR>

" Utility
nnoremap <silent> <leader>r  :Rec<CR>
nnoremap <silent> <leader>S  :Stats<CR>
nnoremap <silent> <leader>x  :Pad<CR>
nnoremap <silent> <leader>P  :Idea<CR>
nnoremap <silent> <leader>k  :Thes<CR>
nnoremap <silent> <leader>X  :Tick<CR>

" Snapshots & graveyard
nnoremap <silent> <leader>ss :Snap<CR>
nnoremap <silent> <leader>sl :Snaps<CR>
vnoremap <silent> <leader>K  :Kill<CR>

" ── Auto hooks ────────────────────────────────────────
augroup inkwell_hooks
  autocmd!
  autocmd VimLeavePre * call inkwell#ambient_stop()
  autocmd VimLeavePre * call inkwell#session_save()
  autocmd VimEnter * nested if g:inkwell_restore_session | call inkwell#session_restore() | endif
  autocmd FileType markdown,text,tex if g:inkwell_void_on_start && !get(b:, 'inkwell_void_active', 0) | call inkwell#void_toggle() | endif
  autocmd VimResized * call inkwell#on_resize()
  autocmd BufReadPost * call inkwell#recent_add()
augroup END

let &cpoptions = s:save_cpo
unlet s:save_cpo
