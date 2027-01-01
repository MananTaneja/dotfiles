# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level
directory is a stow package that mirrors the paths it installs into `$HOME`.

```
dotfiles/
├── lazygit/
│   └── Library/Application Support/lazygit/
│       └── config.yml                    →  ~/Library/Application Support/lazygit/config.yml
├── nvim/
│   └── .config/nvim/
│       ├── init.lua                              →  ~/.config/nvim/init.lua
│       ├── lua/config/*.lua                      →  ~/.config/nvim/lua/config/
│       ├── mkdp/*                                →  ~/.config/nvim/mkdp/
│       ├── templates/*                           →  ~/.config/nvim/templates/
│       └── nvim-pack-lock.json                   →  ~/.config/nvim/nvim-pack-lock.json
├── opencode/
│   └── .config/opencode/
│       ├── cli.json                              →  ~/.config/opencode/cli.json
│       └── themes/*.json                         →  ~/.config/opencode/themes/
├── revdiff/
│   └── .config/revdiff/
│       ├── config                                →  ~/.config/revdiff/config
│       └── themes/*                              →  ~/.config/revdiff/themes/
├── sesh/
│   └── .config/sesh/
│       └── sesh.toml                    →  ~/.config/sesh/sesh.toml
├── tmux/
│   └── .tmux.conf                       →  ~/.tmux.conf
├── wezterm/
│   └── .wezterm.lua                     →  ~/.wezterm.lua
└── zsh/
    ├── .zprofile                        →  ~/.zprofile
    └── .zshrc                           →  ~/.zshrc
```

## WezTerm

macOS terminal config (`.wezterm.lua`) with:

- JetBrains Mono (Medium) at 12pt, 120 fps, 3000 lines of scrollback
- Minimal top tab bar styled with the same Vesper palette as tmux and
  lazygit, hidden when only one tab
- Natural text editing — `Option + ←/→` jumps by word, `Cmd + ←/→` goes to
  start/end of line, `Option + Backspace` deletes a word
- Pane management — `Cmd + d` / `Cmd + h` split horizontally/vertically,
  `Cmd + w` closes a pane, `Cmd + arrows` move between panes
- `Ctrl + d` fuzzy-cd into a directory under `~/Developer`
- `Cmd + k` clears the scrollback, `Cmd + f` searches

### Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ wezterm
```

Restart WezTerm (or reload its config) to pick up changes. Remove it later with
`stow -D -v -t ~ wezterm`.

## OpenCode

Terminal client settings for [OpenCode](https://opencode.ai), including
transparent variants of the default and Vesper themes:

- `opencode-transparent` is a copy of the built-in `opencode` theme with only
  `base.background.base` set to `transparent`, so the terminal's background
  (and WezTerm's 15% transparency) shows through the transcript. Raised
  surfaces such as dialogs and menus stay solid for readability.
- `vesper-transparent` is the built-in Vesper theme with its dark background
  set to `transparent`; panels, dialogs, and diff context backgrounds stay
  solid so text remains readable.
- `cli.json` selects `vesper-transparent` and keeps the rest of the TUI
  configuration — diff tree/wrap, hidden sidebar, hidden thinking, and tabs.

Only the config files are stowed. Runtime state such as `node_modules`,
`service.json`, and package manager files stay in `~/.config/opencode` and are
intentionally not tracked.

### Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ opencode
```

Restart OpenCode (or run `/themes`) if the theme does not appear immediately.
Remove it later with `stow -D -v -t ~ opencode`.

## Neovim

Vanilla Neovim using the built-in `vim.pack` plugin manager (no `lazy.nvim` or
`LazyVim`). Plugins and pinned revisions live in `nvim-pack-lock.json`;
plugins are installed under `~/.local/share/nvim/site/pack/core/opt`.

Included plugins:

- **Colorschemes** — Vesper (default, matches WezTerm/tmux), Tokyo Night
  (`night`), Catppuccin (`mocha`). All render with transparent backgrounds so
  WezTerm's opacity shows through.
- **Cursor** — `smear-cursor.nvim`
- **Git / todos** — `gitsigns.nvim`, `todo-comments.nvim`
- **File manager** — `yazi.nvim` (requires the `yazi` CLI, installed via
  Homebrew), opened manually via keymaps rather than as the default directory
  browser
- **Dashboard** — `snacks.nvim` dashboard on startup (no file arguments),
  configured with custom shortcuts in `lua/config/dashboard.lua`
- **Telescope** — `telescope.nvim`, `telescope-fzf-native.nvim`,
  `plenary.nvim`, keeping the ignore patterns for `node_modules/`,
  `%.cache/`, `vendor/`, `package%-lock%.json`, and `%.git/`
- **LSP / completion** — `nvim-lspconfig`, `mason.nvim`,
  `mason-lspconfig.nvim`, `blink.cmp` (stable v1, manual popup only via
  `<C-Space>`, no snippets). Mason installs `gopls`, `vtsls`, and `marksman`.
- **Treesitter** — `nvim-treesitter` core setup and parsers only (no
  textobjects/autotag extras)
- **Markdown** — `render-markdown.nvim`, `markdown-preview.nvim`

### Colorschemes

Change `local active = "vesper"` in
`nvim/.config/nvim/lua/config/theme.lua` to `"vesper"`, `"tokyonight"`, or
`"catppuccin"`. At runtime use `:Theme` (picker) or `:Theme tokyonight`.
Transparency is reapplied on every `ColorScheme` event.

### Dashboard and file manager

- Starting Neovim without file arguments opens the `snacks.nvim` dashboard
  configured in `lua/config/dashboard.lua`. It shows only your common
  Telescope/Yazi shortcuts — `<leader>ff` Find Files, `<leader>fg` Live Grep,
  `<leader>fb` Buffers, `<leader>sc` Commands, `<leader>fr` Recent Files,
  `<leader>fc` Config, `<leader>e` Yazi, `<leader>q` Toggle Quickfix — and
  those same keymaps work on the dashboard. Closing the last buffer returns to
  the dashboard automatically; reopen it anytime with `:Dashboard`.
- `nvim .` still uses the built-in netrw directory listing (banner hidden)
- `<leader>-` (Space + `-`) — open Yazi in the current file's directory, or
  Neovim's current working directory when the buffer is unnamed
- `<leader>e` (Space + `e`) — open Yazi at the directory Neovim was launched
  in (captured as `vim.g.startup_cwd` on startup)
- Yazi does not replace netrw or open automatically for directories

### Telescope and LSP keymaps

- `<leader>sc` — search all Ex commands: built-in commands (`enew`, `edit`,
  `vsplit`, ...) plus user/plugin commands, with `<CR>` to run the selected
  command. (`:Telescope commands` stays stock and only shows user/plugin
  commands, since `nvim_get_commands()` omits built-ins.)
- `<leader>sk` — search keymaps (including custom ones and their descriptions)
- `<leader>gs` — git status changes with a right-side diff preview
- `<leader>fs` — document symbols for the current buffer
- `<leader>fS` — workspace/project symbols
- `grr` / `<leader>grr` — references (LSP workspace/project-wide)
- `gri` / `<leader>gri` — implementations
- `grt` / `<leader>grt` — type definitions
- `grd` / `<leader>grd` — definitions
- `grD` / `<leader>grD` — declaration
- `grn` / `<leader>grn` — rename symbol
- `gra` / `<leader>gra` — code actions
- `gd` — definition, `gI` — implementation, `gy` — type definition
  (all Telescope; native declaration remains on `gD`)
- `<leader>ca` / `<leader>cr` — code actions / rename (existing aliases)
- `<leader>cf` — format via LSP
- `<leader>q` — toggle quickfix window

All Telescope LSP/git pickers use a horizontal layout with preview on the
right. LSP references/symbols search the project/workspace indexed by the
language server (not just the current file).

### Templates

`<leader>it` (Space, `i`, `t`) lists files in `~/.config/nvim/templates/` and
inserts the chosen template below the cursor. Add new templates to
`nvim/.config/nvim/templates/`.

### Snippets

`<leader>is` (Space, `i`, `s`) or `:Snippets` opens a Telescope picker listing
the snippets in `nvim/.config/nvim/lua/config/snippets.lua` with a preview of
the expanded text. Selecting one inserts the expanded text at the cursor (for
example, selecting "Today's date" inserts today's date).

### Markdown preview

`<leader>cp` opens the current Markdown buffer in `markdown-preview.nvim` in
the browser (run it again to stop), and `<leader>um` toggles the in-buffer
`render-markdown` view. The HTML preview is customised in
`nvim/.config/nvim/mkdp/` and wired up in `lua/config/plugins.lua`:

- **Theme** — `mkdp/theme.css` starts from tweakcn's *Amber Minimal* shadcn
  theme, warmed up to match Vesper: near-black surfaces and a peach accent.
  The light theme is a warm paper palette with a darker amber for link
  contrast. `theme = "dark"` pins the preview to dark; change it to `""` to
  follow the system or use the sun/moon button in the page header to switch
  for the session.
- **Fonts** — prose uses **SN Pro** and code blocks/inline code use
  **JetBrains Mono**, both picked up from the locally installed fonts by family
  name (`--font-sans` / `--font-mono`). System fallbacks apply on machines
  without them.
- **Markdown styles** — `mkdp/markdown.css` replaces the built-in stylesheet
  with SN Pro typography (tighter headings, softer links, full-width rounded
  tables, tinted blockquotes/alerts, custom task checkboxes). The page column
  scales from 820px on laptops up to 1440px on larger screens, with padding
  and font size easing up to match. Markdown buffers use 4-space indentation
  (`ConfigMarkdownWrap` in `lua/config/options.lua`) so nested ordered lists
  parse as sublists rather than flattening.
- **Code highlighting** — `mkdp/highlight.css` replaces the generic GitHub
  highlight colors with a Vesper-toned palette (rose keywords, peach
  functions, tan constants, sage strings, lavender built-ins).

### Dependencies and updates

- `:packupdate` — update/install `vim.pack` plugins from the lockfile
- `:MasonUpdate` / `:MasonInstall <package>` — update the Mason registry/tools
- `:TSUpdate` — update installed Treesitter parsers
- `~/.local/share/nvim/mason/bin` is added to `PATH` in `config/options.lua`
  so `gopls`, `vtsls`, `marksman`, and the `tree-sitter` CLI are found
- `yazi` and `ya` are provided by the Homebrew `yazi` package
  (`brew install yazi`)
- On install/update, `PackChanged` hooks compile `telescope-fzf-native` with
  `make` and download the `markdown-preview.nvim` binary

### Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ nvim
```

Remove it later with `stow -D -v -t ~ nvim`.

## RevDiff

Transparent variants of RevDiff's bundled themes:

- `vesper-transparent` follows the terminal Vesper palette: tan borders and
  accents, peach annotations, mint additions, coral removals, and
  `rose-pine-moon` syntax highlighting. Tree, diff, cursor, and status-bar
  backgrounds are omitted so the terminal background (and WezTerm's
  transparency) shows through; add/remove/modify line backgrounds stay solid
  for readability.
- `colorblind-dark-transparent` keeps the original colorblind palette and
  `modus-vivendi` syntax highlighting with the same transparent treatment.
- `config` selects `vesper-transparent` as the default theme. RevDiff loads
  local themes before the embedded gallery, so the variants sit alongside the
  bundled themes.
- Run `revdiff --list-themes` to confirm they are picked up; switch back with
  `revdiff --theme colorblind-dark-transparent` or the opaque
  `revdiff --theme colorblind-dark`.

### Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ revdiff
```

Remove it later with `stow -D -v -t ~ revdiff`.

## Lazygit

Lazygit config themed to match the Vesper palette used by WezTerm and tmux:

- Focused borders, footer options, and copied-commit highlights use Vesper tan
  (`#e6b99d`); unfocused borders and the selected-line background use the
  near-black surfaces (`#2a2a2a`, `#1c1c1c`)
- Search borders and the marked rebase base use Vesper peach (`#f5a191`);
  unstaged files and fix branches share that red accent
- Default text is `#ffffff`, authors use lavender (`#aca1cf`), and branch
  colours follow the rest of the Vesper palette (`#90b99f`, `#ffc799`,
  `#ff8080`, `#e29eca`, …)

The existing `customCommands` entry for PR creation with `gh` and the GUI
settings (`disableStartupPopups`, hidden bottom line) are preserved.

macOS lazygit reads `~/Library/Application Support/lazygit/config.yml`, so this
package mirrors that path instead of `~/.config`. Runtime files such as
`state.yml` stay alongside it and are not tracked.

### Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ lazygit
```

Remove it later with `stow -D -v -t ~ lazygit`.

## Sesh

[sesh](https://github.com/joshmedeski/sesh) manages tmux sessions. In tmux it
is bound to `prefix + s`, and the picker lists only running tmux sessions and
the projects configured in `sesh.toml`.

The config is a separate stow package:

```bash
cd ~/Developer/dotfiles
stow -v -t ~ sesh
```

Remove it later with `stow -D -v -t ~ sesh`.

`sesh.toml` defines two projects, **Job Scraper** (`~/Developer/job-scraper`)
and **Dotfiles** (`~/Developer/dotfiles`). Each opens three windows on
creation:

1. `lazygit`
2. `revdiff`
3. an empty shell

Try it outside the popup with `sesh list`, then `sesh connect job-scraper` or
`sesh connect dotfiles`.

`prefix + s` opens sesh's built-in picker in a centered 60% × 60% tmux popup.
It shows only running tmux sessions and the projects configured in
`sesh.toml`, hides duplicates and the current session, keeps icons on, and has
no preview pane. Running sessions are listed by most recent attachment, so the
one you used last is at the top; pressing Enter switches straight to it.

Inside the picker, `ctrl-x` kills a running session after asking for
confirmation. Configured projects that are not running stay in the list (they
always show because of `sesh.toml`); `ctrl-x` on one explains that it cannot be
removed from the picker because it is defined in a file.

The two icons you will normally see are the blue split-pane glyph for a running
tmux session and the grey gear glyph for a configured project that is not
running yet. The green pane glyph, cyan folder (zoxide) and yellow tmuxinator
glyph only appear when those sources are enabled; this setup lists neither.

## tmux

macOS (Apple Silicon) config with:

- **sesh** — native session picker in a tmux popup (`prefix + s`)
- **tmux-fzf** — fuzzy management menu (`prefix + F`): switch, rename, kill, move, link and swap sessions, windows and panes
- **tmux-resurrect** + **tmux-continuum** — save/restore sessions, auto-save every 5 min, auto-restore on start (detached)
- **tmux-statusline** — powerline status bar with the Vesper theme (matches WezTerm and lazygit)
- **Vim mode** — vi keys in copy mode, `prefix + h/j/k/l` pane navigation
- **Prefix is `Ctrl-z`** (double-press sends a literal `Ctrl-z` to the shell)
- **Prefix indicator** — the left status segment changes while `Ctrl-z` is
  waiting for the next key
- **Option + 1..9** window switching (no prefix)
- **Extended keys** — apps can tell Shift+Enter, Ctrl+Enter, and similar from
  plain Enter (e.g. newline vs. submit in OpenCode)
- Sensible terminal defaults: true colour, clipboard, 50k history, mouse, 1-based indexes

### 1. Install dependencies

```bash
brew install fzf sesh
```

Zoxide is no longer required for this setup; the picker intentionally lists
only running tmux sessions and configured projects. FZF is still used by the
`prefix + F` tmux-fzf menu, not by the sesh picker.

> The statusline comes from the `jazho76/tmux-statusline` plugin using its
> built-in **Vesper** theme, so it matches WezTerm and lazygit. A Nerd/Powerline
> font is needed for the status bar separators and icons (JetBrainsMono Nerd
> Font is already installed). `tmux-continuum` is kept last in the plugin list
> so its autosave hook is prepended to the statusline's `status-right`.

### 2. Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ tmux
```

Remove it later with `stow -D -v -t ~ tmux`.

### 3. Install the plugins

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Start tmux and press `prefix + I` (capital i) to install the plugins. On a
brand-new setup you can also run:

```bash
tmux new-session -d && tmux source-file ~/.tmux.conf
```

Then reload the config: `tmux source-file ~/.tmux.conf` (or `prefix + r`).

On the first start, continuum may restore the previously saved session. Save a
snapshot manually with `prefix + Ctrl-s`, restore with `prefix + Ctrl-r`.

### Saving & restoring

Continuum saves automatically every 5 minutes and restores on the next tmux
server start. Restored sessions are created **detached** — tmux starts them
without attaching a client.

Manual commands (work from inside or outside tmux):

```bash
# save now
~/.tmux/plugins/tmux-resurrect/scripts/save.sh

# restore now (creates sessions detached)
~/.tmux/plugins/tmux-resurrect/scripts/restore.sh
```

Inside tmux the same actions are on `prefix + Ctrl-s` and `prefix + Ctrl-r`.
Snapshots live in `~/.local/share/tmux/resurrect` (or `~/.tmux/resurrect` if
that directory already exists).

To start tmux **without attaching** and let continuum restore everything
detached, run:

```bash
tmux start-server
```

Then attach when you're ready with `tmux attach` (or `tmux attach -t work`).

### 4. Make Option work as Meta (macOS)

`Option + 1..9` only reaches tmux if the terminal sends it as `Esc` + digit.
Set this once in your terminal:

| Terminal | Setting |
| --- | --- |
| iTerm2 | Settings → Profiles → Keys → **Left Option key: Esc+** |
| Terminal.app | Settings → Profiles → Keyboard → **Use Option as Meta key** |
| Ghostty | `macos-option-as-alt = true` |
| Kitty | `macos_option_as_alt yes` |
| WezTerm | Left Option works by default; add `send_composed_key_when_left_alt_is_pressed = false` if needed |
| Alacritty | `option_as_alt = "Both"` |
| VS Code terminal | `"terminal.integrated.macOptionIsMeta": true` |

### Keys

| Key | Action |
| --- | --- |
| `Ctrl-z` | Prefix (leader); press twice to send a literal `Ctrl-z` |
| `Option + 1..9` / `Option + 0` | Switch to window 1..9 / 10 (no prefix) |
| `prefix + s` | sesh picker: running tmux sessions + configured projects (`ctrl-x` kills a running session after confirmation) |
| `prefix + F` | tmux-fzf menu (rename/kill/swap sessions, windows, panes) |
| `prefix + r` | Reload config |
| `prefix + Ctrl-s` / `Ctrl-r` | Resurrect save / restore |
| `prefix + h/j/k/l` | Move between panes (vim style) |
| `prefix + \|` / `-` | Split horizontal / vertical in current directory |
| `prefix + [` | Enter copy mode (vi keys; `v` select, `y`/`Enter` copy) |

The status bar, window list, pane borders and popups are configured by the
[`tmux-statusline`](https://github.com/jazho76/tmux-statusline) plugin. The
active palette is set in `~/.tmux.conf`:

```tmux
set -g @statusline-theme 'vesper'
```

To switch themes, change that value (or run `prefix + :` and enter
`statusline-theme` to pick one interactively with live preview), then reload.
The plugin ships themes such as `tokyonight`, `gruvbox`, `catppuccin`,
`rosepine` and `dracula`.

## Zsh

Shell startup files for the interactive login shell:

- `.zshrc` — Oh My Zsh with `git`, `zsh-autosuggestions`, and
  `zsh-syntax-highlighting`, the spaceship prompt, fnm, fzf key bindings,
  case-insensitive menu completion, editor/Go/Yarn/Homebrew paths, and the
  `dev`/`lg`/`gmerge`/`brewUp`/`oc` aliases.
- `.zprofile` — login-shell setup: Homebrew shellenv and the Docker Desktop
  and `~/.local/bin` PATH entries.

`~/.zsh_history` and `~/.zsh_sessions` are shell runtime state and are
intentionally not tracked.

### Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ zsh
```

Remove it later with `stow -D -v -t ~ zsh`.
