# Inkwell — Your 10x Writing & Coding Guide

You have two modes: `wvim` for writing and `cvim` for coding.
Both run inside tmux sessions automatically.

---

## PART 1: THE BASICS (Start Here)

### Opening and Closing

```
wvim chapter.md          open file in writing mode
cvim app.py              open file in coding mode
```

Inside vim:
```
:w                       save
:q                       quit
:wq                      save and quit
:qa!                     quit everything without saving
```

You will ALWAYS be in one of two modes:
- **Normal mode** — you're navigating, not typing. This is home base.
- **Insert mode** — you're typing text. Press `Esc` to go back to normal.

### Entering Insert Mode (start typing)

```
i                        insert before cursor
a                        insert after cursor
o                        open new line below and insert
O                        open new line above and insert
A                        insert at end of line
```

Press `Esc` to return to normal mode. Always.

### Moving Around

```
h j k l                  left, down, up, right (or use arrow keys)
w                        jump forward one word
b                        jump back one word
0                        start of line
$                        end of line
gg                       top of file
G                        bottom of file
Ctrl-d                   scroll down half page
Ctrl-u                   scroll up half page
```

### The Golden Rule

Vim commands are a **verb + noun** language:

```
d = delete,  c = change,  y = yank (copy),  v = select

w = word,  $ = end of line,  gg = top,  G = bottom
```

Combine them:
```
dw                       delete word
d$                       delete to end of line
dd                       delete entire line
yy                       copy entire line
p                        paste after cursor
P                        paste before cursor
cw                       change word (deletes word, puts you in insert)
cc                       change entire line
```

### Undo / Redo

```
u                        undo
Ctrl-r                   redo
```

Your undo history is PERSISTENT — survives closing and reopening files.

### Search

```
/word                    search forward for "word"
?word                    search backward
n                        next match
N                        previous match
Esc                      clear search highlight
```

### Select, Copy, Paste

```
v                        start visual selection (character)
V                        start visual selection (whole lines)
y                        copy selection
d                        delete selection
p                        paste
```

---

## PART 2: WRITING MODE (wvim)

### Your Leader Key

Your leader key is `\` (backslash). All inkwell commands start with it.

### Daily Workflow

```
wvim chapter.md          open your chapter
\v                       enter void mode (distraction-free)
```

Now just write. When you're done:

```
\g                       git add + commit + push (one key!)
:wq                      save and quit
```

### Writing Commands

| Key | Command | What |
|---|---|---|
| `\v` | `:Void` | Distraction-free mode — hides everything |
| `\f` | `:Focus` | Dims everything except current paragraph |
| `\H` | `:Hway` | Hemingway mode — disables backspace, write forward only |
| `\d` | `:Daily` | Open today's daily note |
| `\g` | `:Wgit` | Git push current file with word count commit |
| `\a` | `:Cor` | Toggle autocorrect (90+ common typos) |
| `\T` | `:Squote` | Toggle smart quotes ("curly") and em dashes |
| `\e` | `:Spacing` | Toggle double-newline paragraph spacing |
| `\]` | `:Wid +` | Make text column wider |
| `\[` | `:Wid -` | Make text column narrower |

### Spell Check

Misspelled words show in color: pink = wrong, ice blue = capitalization.

```
\n                       jump to next spelling error
\p                       jump to previous spelling error
\s                       show correction suggestions (pick a number)
```

### Analysis — Check Your Writing Quality

| Key | Command | What |
|---|---|---|
| `\R` | `:Readable` | Readability score (Flesch-Kincaid grade level) |
| `\L` | `:Lint` | Highlight weak writing (adverbs, passive voice, weasel words, filler) |
| `\q` | `:Freq` | Word frequency — find overused words |
| `\Q` | `:Over` | Highlight overused words in the text |
| `\h` | `:Heat` | Sentence heatmap — color by length |
| `\y` | `:Rhythm` | Prose rhythm graph — visualize sentence variation |
| `\C` | `:Cliche` | Highlight cliches |
| `\W` | `:Starts` | Flag repeated sentence starters |
| `\D` | `:Dial` | Dialogue vs narration balance |
| `\c` | `:Secs` | Word count per section/chapter |

### Snapshots & Versioning

```
\ss                      save a snapshot of current file
\sl                      list snapshots and diff against current
```

### Kill Your Darlings

Select text you want to cut but might want back later:

```
V                        enter line selection
(select lines with j/k)
\K                       kill — deletes from file, saves to graveyard
:Dead                    view your graveyard
```

### Writing Sprints & Goals

```
:Goal 1000               set a 1000-word target
:Sprint 25               start a 25-minute sprint (Pomodoro)
:Sstop                   end sprint early and see results
```

### Other Utilities

| Key | Command | What |
|---|---|---|
| `\P` | `:Idea` | Random writing prompt |
| `\x` | `:Pad` | Scratch buffer for quick notes |
| `\k` | `:Thes` | Thesaurus lookup for word under cursor |
| `\r` | `:Rec` | Recently opened files |
| `\S` | `:Stats` | Writing stats (streak, daily words, sprints) |
| `:Jot some thought` | | Quick-append to daily note without leaving |
| `:Snap draft-2` | | Named snapshot |
| `:Cur green` | | Retro green cursor |
| `:Cur amber` | | Retro amber cursor |
| `:Night` | | Switch theme by time of day |
| `:Export` | | Export clean text (strips markdown) |

### Heading Navigation (Markdown)

```
]]                       jump to next heading
[[                       jump to previous heading
\o                       list all headings (outline)
```

---

## PART 3: CODING MODE (cvim)

### Layout

When you run `cvim file.py`, you get:
- **Top pane (80%)**: vim with your code
- **Bottom pane (20%)**: shell for running commands

Switch between them: `Ctrl-j` (go to bottom) / `Ctrl-k` (go to top)

### File Navigation

| Key | Command | What |
|---|---|---|
| `\n` | `:NERDTreeToggle` | Toggle file tree sidebar |
| `\N` | `:NERDTreeFind` | Find current file in tree |
| `\p` | `:Files` | Fuzzy find any file (start typing to filter) |
| `\/` | `:Rg` | Search across ALL files (ripgrep) |
| `\b` | `:Buffers` | Switch between open files |
| `\h` | `:History` | Recently opened files |
| `\l` | `:BLines` | Search lines in current file |

### Editing Code

```
gcc                      comment/uncomment current line
(select lines) gc        comment/uncomment selection
\;                       same as gcc (comment toggle)
```

### Surround (change brackets, quotes, tags)

```
cs"'                     change surrounding " to '
cs'`                     change surrounding ' to `
ds"                      delete surrounding "
ysiw"                    wrap word in "
ysiw(                    wrap word in ( )
```

### Git Integration

The gutter (left margin) shows changes: `+` added, `~` modified, `_` deleted.

```
]g                       jump to next change
[g                       jump to previous change
\gs                      stage this change (git add just this hunk)
\gu                      undo this change (revert hunk)
\gp                      preview this change (see the diff)
```

### Splits & Windows

```
:vsplit file.py          open file in vertical split
:split file.py           open file in horizontal split
Ctrl-h                   move to left split
Ctrl-l                   move to right split
Ctrl-j                   move to bottom split
Ctrl-k                   move to top split
```

### Code Navigation

```
*                        search for word under cursor (forward)
#                        search for word under cursor (backward)
%                        jump to matching bracket
gd                       go to local definition
gf                       go to file under cursor
```

### Tabs (Multiple Files)

```
:tabnew file.py          open file in new tab
gt                       next tab
gT                       previous tab
:tabclose                close current tab
```

### Terminal Pane

```
\t                       open terminal at bottom
Ctrl-w N                 switch terminal to normal mode (scroll up)
i                        switch back to terminal input
exit                     close terminal
```

### Useful Code Tricks

```
>                        indent selection (in visual mode)
<                        unindent selection
=                        auto-indent selection
gg=G                     auto-indent entire file
gq                       reflow/rewrap selection
~                        toggle case of character
gU                       uppercase selection
gu                       lowercase selection
```

---

## PART 4: TMUX

### The Prefix Key

All tmux commands start with `Ctrl-a` (hold Ctrl, press a, release, then press the next key).

### Essential tmux

```
Ctrl-a |                 split pane vertically (side by side)
Ctrl-a -                 split pane horizontally (top/bottom)
Ctrl-a h/j/k/l           move between panes
Ctrl-a w                 switch to writing session
Ctrl-a e                 switch to coding session
Ctrl-a d                 detach (leave session running in background)
Ctrl-a C                 new window (tab)
Ctrl-a 1/2/3             switch to window by number
Ctrl-a r                 reload tmux config
```

### Sessions

Your sessions persist in the background. If you detach or close Terminal:

```
tmux ls                  list running sessions
tmux attach -t writing   reattach to writing session
tmux attach -t coding    reattach to coding session
tmux kill-session -t name  kill a session
```

### Scrolling in tmux

```
Ctrl-a [                 enter scroll mode
q                        exit scroll mode
(use j/k or arrows to scroll)
v                        start selection
y                        copy selection to clipboard
```

### Resizing Panes

```
Alt-Left/Right/Up/Down   resize current pane (no prefix needed)
```

---

## PART 5: POWER MOVES

### Chaining Vim Commands (Macros)

Record a sequence and replay it:

```
qa                       start recording macro into register "a"
(do your editing actions)
q                        stop recording
@a                       replay the macro
10@a                     replay it 10 times
```

Example: You want to add "- " to the start of every line. Go to first line:
```
qa          start recording
I- Esc      insert "- " at start, return to normal
j           move down one line
q           stop recording
50@a        replay on next 50 lines
```

### Dot Command (Repeat Last Edit)

The `.` key repeats your last edit. This is incredibly powerful:

```
cw hello Esc             change word to "hello"
n                        find next occurrence
.                        change that word to "hello" too
n.n.n.                   keep going
```

### Text Objects (Edit by Meaning)

These work with `d` (delete), `c` (change), `y` (copy), `v` (select):

```
diw                      delete inner word
daw                      delete a word (including space)
dis                      delete inner sentence
das                      delete a sentence
dip                      delete inner paragraph
dap                      delete a paragraph
di"                      delete inside quotes
da"                      delete quotes and contents
di(                      delete inside parentheses
di{                      delete inside braces
dit                      delete inside HTML tag
```

The `i` means "inside" (don't include delimiters).
The `a` means "around" (include delimiters).

### Multiple Files

```
:e file.md               open another file
:bn                      next buffer (open file)
:bp                      previous buffer
\b                       fuzzy buffer list (coding mode)
```

### Find and Replace

```
:%s/old/new/g            replace all "old" with "new" in file
:%s/old/new/gc           replace with confirmation (y/n each)
:5,20s/old/new/g         replace only in lines 5-20
```

### Marks (Bookmarks)

```
ma                       set mark "a" at current position
'a                       jump to mark "a"
''                       jump to last position
```

### Registers (Multiple Clipboards)

```
"ayy                     yank line into register "a"
"ap                      paste from register "a"
"bdd                     delete line into register "b"
:reg                     show all registers
```

### Quick File Operations

```
:w new-name.md           save as new file
:!ls                     run shell command
:r !date                 insert output of command into file
:r file.txt              insert contents of file
```

---

## PART 6: DAILY WORKFLOWS

### Morning Writing Session

```
wvim                              open writing mode
  \d                              open daily note
  (write morning thoughts)
  :w                              save
  Ctrl-a C                        new tmux window
  vim chapter.md                  open your chapter
  \v                              void mode
  :Sprint 25                      25-min sprint
  (write until timer ends)
  \g                              push to git
  :qa                             done
```

### Editing Session

```
wvim chapter.md
  \L                              turn on lint (see weak writing)
  \R                              check readability score
  \h                              sentence heatmap (find long sentences)
  \q                              word frequency (find overused words)
  (edit based on findings)
  \ss                             snapshot before big changes
  (make aggressive edits)
  \sl                             diff against snapshot if needed
  \g                              push
```

### Coding Session

```
cvim .                            open coding mode in current dir
  \n                              open file tree
  (navigate to file, press Enter)
  (edit code)
  Ctrl-j                          jump to bottom terminal pane
  python app.py                   run your code
  Ctrl-k                          jump back to vim
  (fix issues)
  Ctrl-j                          back to terminal
  !!                              re-run last command
  Ctrl-k                          back to vim
  \gs                             stage git changes
  :!git commit -m "fix bug"       commit
```

### Switching Between Writing and Coding

```
Ctrl-a w                 switch to writing session
Ctrl-a e                 switch to coding session
```

Both sessions run in the background. Your cursor position,
open files, and undo history are all preserved.

---

## PART 7: CHEAT CARD

Print this. Keep it next to your keyboard until it's muscle memory.

```
ESSENTIALS          WRITING             CODING
─────────────       ─────────           ─────────
i    insert          \v   void mode      \n   file tree
Esc  normal          \g   git push       \p   find file
:w   save            \d   daily note     \/   search all
:q   quit            \a   autocorrect    gcc  comment
dd   delete line     \L   lint           \b   buffers
yy   copy line       \R   readability    ]g   next change
p    paste           \c   section wc     \gs  stage hunk
u    undo            \ss  snapshot       \t   terminal
/    search          \P   prompt         cs"' change surr
n    next match      \H   hemingway      \;   comment

MOVEMENT             TMUX
─────────           ─────────
w    next word       Ctrl-a   prefix
b    prev word       |        vsplit
gg   top             -        hsplit
G    bottom          h/j/k/l  move pane
0    line start      w        → writing
$    line end        e        → coding
]]   next heading    d        detach
[[   prev heading    [        scroll mode

POWER
─────────
.    repeat last edit
*    search word under cursor
dis  delete sentence
dap  delete paragraph
di"  delete inside quotes
qa   record macro → q stop → @a replay
:%s/old/new/g  find & replace
```
