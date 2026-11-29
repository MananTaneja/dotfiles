# dotfiles

Managed with [GNU Stow](https://www.gnu.org/software/stow/). Each top-level
directory is a stow package that mirrors the paths it installs into `$HOME`.

```
dotfiles/
├── lazygit/
│   └── Library/Application Support/lazygit/
│       └── config.yml                    →  ~/Library/Application Support/lazygit/config.yml
├── opencode/
│   └── .config/opencode/
│       ├── cli.json                              →  ~/.config/opencode/cli.json
│       └── themes/opencode-transparent.json      →  ~/.config/opencode/themes/
├── revdiff/
│   └── .config/revdiff/
│       ├── config                                →  ~/.config/revdiff/config
│       └── themes/colorblind-dark-transparent    →  ~/.config/revdiff/themes/
├── tmux/
│   ├── .tmux.conf                       →  ~/.tmux.conf
│   └── .config/tmux/tokyonight_*.tmux   →  ~/.config/tmux/
└── wezterm/
    └── .wezterm.lua                     →  ~/.wezterm.lua
```

## WezTerm

macOS terminal config (`.wezterm.lua`) with:

- JetBrains Mono (Medium) at 12pt, 120 fps, 3000 lines of scrollback
- Minimal top tab bar styled with the same Tokyo Night palette as the tmux
  theme, hidden when only one tab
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

Terminal client settings for [OpenCode](https://opencode.ai), including a
transparent variant of its default theme:

- `opencode-transparent` is a copy of the built-in `opencode` theme with only
  `base.background.base` set to `transparent`, so the terminal's background
  (and WezTerm's 20% transparency) shows through the transcript. Raised
  surfaces such as dialogs and menus stay solid for readability.
- `cli.json` selects that theme and keeps the rest of the TUI configuration —
  diff tree/wrap, hidden sidebar, hidden thinking, tabs, and the Herdr plugin.

Only the config files are stowed. Runtime state such as `node_modules`,
`service.json`, package manager files, and the Herdr integration stay in
`~/.config/opencode` and are intentionally not tracked.

### Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ opencode
```

Restart OpenCode (or run `/themes`) if the theme does not appear immediately.
Remove it later with `stow -D -v -t ~ opencode`.

## RevDiff

Transparent variant of RevDiff's bundled `colorblind-dark` theme:

- `colorblind-dark-transparent` keeps the same palette and `modus-vivendi`
  syntax highlighting, but omits the tree-pane, diff-pane, cursor, and status
  bar backgrounds so the terminal background (and WezTerm's window
  transparency) shows through. Add/remove/modify line backgrounds stay solid so
  diffs remain readable.
- `config` selects the transparent variant as the default theme. RevDiff loads
  local themes before the embedded gallery, so the variant sits alongside the
  bundled `colorblind-dark`.
- Run `revdiff --list-themes` to confirm it is picked up; switch back to the
  opaque theme with `revdiff --theme colorblind-dark`.

### Stow the package

```bash
cd ~/Developer/dotfiles
stow -v -t ~ revdiff
```

Remove it later with `stow -D -v -t ~ revdiff`.

## Lazygit

Lazygit config themed to match `~/.config/tmux/tokyonight_night.tmux`:

- Focused borders and footer options use the tmux blue (`#7aa2f7`);
  unfocused borders and the selected-line background use the pane
  border/selection colour (`#3b4261`)
- Search borders and the marked rebase base use the prefix-highlight yellow
  (`#e0af68`); copied commits invert to blue, and unstaged files use Tokyo Night
  red (`#f7768e`)
- Default text, author colours, and branch-name colours follow the rest of the
  Tokyo Night palette (`#c0caf5`, `#a9b1d6`, `#9ece6a`, `#bb9af7`, …)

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

## tmux

macOS (Apple Silicon) config with:

- **tmux-sessionx** — fuzzy session switcher (`prefix + s`)
- **tmux-fzf** — fuzzy management menu (`prefix + F`): switch, rename, kill, move, link and swap sessions, windows and panes
- **tmux-resurrect** + **tmux-continuum** — save/restore sessions, auto-save every 5 min, auto-restore on start (detached)
- **Tokyo Night** theme
- **Vim mode** — vi keys in copy mode, `prefix + h/j/k/l` pane navigation
- **Prefix is `Ctrl-z`** (double-press sends a literal `Ctrl-z` to the shell)
- **Option + 1..9** window switching (no prefix)
- **Extended keys** — apps can tell Shift+Enter, Ctrl+Enter, and similar from
  plain Enter (e.g. newline vs. submit in OpenCode)
- Sensible terminal defaults: true colour, clipboard, 50k history, mouse, 1-based indexes

### 1. Install dependencies

```bash
brew install fzf
```

Optional extras:

```bash
brew install zoxide   # then uncomment @sessionx-zoxide-mode in .tmux.conf
```

> The Tokyo Night theme is vendored from `folke/tokyonight.nvim` as plain tmux
> config, so there is no Bash 4 dependency and nothing runs through your shell.
> A Nerd/Powerline font is only needed for the status bar separators
> (JetBrainsMono Nerd Font is already installed).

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
| `prefix + s` | tmux-sessionx (sessions; `ctrl-w` toggles window view, `ctrl-x` projects) |
| `prefix + F` | tmux-fzf menu (rename/kill/swap sessions, windows, panes) |
| `prefix + r` | Reload config |
| `prefix + Ctrl-s` / `Ctrl-r` | Resurrect save / restore |
| `prefix + h/j/k/l` | Move between panes (vim style) |
| `prefix + \|` / `-` | Split horizontal / vertical in current directory |
| `prefix + [` | Enter copy mode (vi keys; `v` select, `y`/`Enter` copy) |

The theme is sourced from `~/.config/tmux/tokyonight_night.tmux`. To switch
variants, change that line in `.tmux.conf` to one of the vendored files:
`tokyonight_storm.tmux`, `tokyonight_moon.tmux`, or `tokyonight_day.tmux`.
If your terminal already has a Tokyo Night background, the theme still paints
the status bar with its own colours (the vendored files have no transparency
flag).
