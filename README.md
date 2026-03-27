# InkwellVim

A prose-first writing environment for Vim. Distraction-free, opinionated, built for writers who want the power of Vim without the friction.

Also includes a separate coding mode with its own config, plugins, and colorscheme.

## What You Get

**Writing mode** (`wvim`) — a clean, dark, focused environment for prose:
- Void mode (distraction-free, centered text, hidden chrome)
- Focus mode (dims everything except current paragraph)
- Hemingway mode (disables backspace — write forward only)
- Autocorrect, smart quotes, auto-capitalization
- Prose linting (highlights adverbs, passive voice, weasel words, filler)
- Readability scoring (Flesch-Kincaid)
- Sentence heatmap, rhythm graph, cliche detection
- Word frequency analysis, repeated starter detection
- Section word counts, heading navigation, markdown folding
- Writing sprints with timer, word goals with progress bar
- Draft snapshots (lightweight versioning without git)
- Darlings graveyard (deleted text saved for later)
- One-key git push with word count in commit message
- Daily notes, scratch pad, writing prompts
- Session restore, recent files, writing stats
- Ambient sounds (rain, cafe, fire — requires sox)
- Custom colorschemes: inkwell (dark void) and phosphor (retro green terminal)

**Coding mode** (`cvim`) — a fast, no-nonsense coding setup:
- NERDTree file explorer
- fzf fuzzy finder (files, buffers, lines, ripgrep)
- Git gutter (inline change markers)
- Surround and commentary plugins
- Enhanced syntax highlighting (Python, Java, SQL, SPARQL, RDF)
- Auto-pairs, highlighted yank, trailing whitespace cleanup
- Lightline status bar with git branch

**tmux integration** — both modes launch inside tmux sessions:
- `wvim` creates a clean full-screen writing session
- `cvim` creates a split session (vim top, shell bottom)
- Switch between sessions with `Ctrl-a w` / `Ctrl-a e`
- Sessions persist in the background

## Install

### Prerequisites

```bash
brew install tmux fzf ripgrep sox   # sox optional, for ambient sounds
```

### Setup

```bash
git clone https://github.com/AceFlickshot/InkwellVim.git
cd InkwellVim

# Copy configs
cp config/vimrc.writing ~/.vimrc
cp config/vimrc.coding ~/.vimrc.code
cp config/vimrc.shared ~/.vimrc.shared
cp config/tmux.conf ~/.tmux.conf

# Install the plugin
mkdir -p ~/.vim/pack/inkwell/opt/inkwell
cp -r plugin/ autoload/ colors/ ~/.vim/pack/inkwell/opt/inkwell/

# Install colorschemes globally
cp colors/* ~/.vim/colors/

# Install lightline theme
mkdir -p ~/.vim/autoload/lightline/colorscheme
cp lightline/inkwell.vim ~/.vim/autoload/lightline/colorscheme/

# Install launcher scripts
mkdir -p ~/.local/bin
cp bin/wvim bin/cvim ~/.local/bin/
chmod +x ~/.local/bin/wvim ~/.local/bin/cvim

# Add to PATH (add this to ~/.zshrc)
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc

# Install vim-plug (if not already installed)
curl -fLo ~/.vim/autoload/plug.vim --create-dirs \
  https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim

# Install plugins for both modes
vim -u ~/.vimrc -c 'PlugInstall' -c 'qa'
vim -u ~/.vimrc.code -c 'PlugInstall' -c 'qa'
```

## Usage

```bash
wvim chapter.md          # open in writing mode
cvim app.py              # open in coding mode
```

See [inkwell-guide.md](inkwell-guide.md) for the full guide with every keybinding, command, and workflow.

## Quick Reference

### Writing Mode

| Key | What |
|-----|------|
| `\v` | Void mode (distraction-free) |
| `\f` | Focus mode (dim non-current paragraph) |
| `\H` | Hemingway mode (no backspace) |
| `\g` | Git push |
| `\d` | Daily note |
| `\a` | Autocorrect toggle |
| `\L` | Prose lint |
| `\R` | Readability score |
| `\h` | Sentence heatmap |
| `\c` | Section word counts |
| `\ss` | Save snapshot |
| `V`+`\K` | Kill darlings |
| `]]`/`[[` | Next/prev heading |

### Coding Mode

| Key | What |
|-----|------|
| `\n` | File tree |
| `\p` | Find file |
| `\/` | Search all files |
| `\b` | Switch buffer |
| `gcc` | Toggle comment |
| `cs"'` | Change surround |
| `]g`/`[g` | Next/prev git change |
| `\gs` | Stage hunk |

### tmux

| Key | What |
|-----|------|
| `Ctrl-a \|` | Split vertical |
| `Ctrl-a -` | Split horizontal |
| `Ctrl-a w` | Switch to writing |
| `Ctrl-a e` | Switch to coding |
| `Ctrl-a d` | Detach |

## Colorschemes

- **inkwell** — near-black void, warm gray text, muted blue accents (matched to Kanso Zen)
- **phosphor** — retro green-on-black P1 phosphor terminal

## License

MIT
