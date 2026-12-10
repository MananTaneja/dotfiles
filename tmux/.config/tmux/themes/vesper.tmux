# Vesper palette for tmux.
# Defines the @theme_* variables consumed by ~/.config/tmux/theme.tmux.
# Source this before the layout in ~/.tmux.conf.

set -g @theme_bg           "#101010"  # status bar, inactive windows, popup background
set -g @theme_surface      "#1c1c1c"  # current window, mode/message background
set -g @theme_border       "#2a2a2a"  # inactive pane borders
set -g @theme_fg           "#e6b99d"  # primary text, accents, active borders
set -g @theme_muted        "#a0a0a0"  # inactive window text, empty prefix circle
set -g @theme_on_accent    "#101010"  # text drawn on accent backgrounds
set -g @theme_prefix       "#f5a191"  # filled prefix circle
set -g @theme_popup_fg     "#ffffff"
set -g @theme_popup_bg     "#101010"
set -g @theme_popup_border "#e6b99d"
