# Vesper for tmux — colors adapted from the Vesper WezTerm palette.
# Layout based on folke/tokyonight.nvim extras/tmux. Pure tmux config.

set -g mode-style "fg=#e6b99d,bg=#1c1c1c"

set -g message-style "fg=#e6b99d,bg=#1c1c1c"
set -g message-command-style "fg=#e6b99d,bg=#1c1c1c"

set -g pane-border-style "fg=#2a2a2a"
set -g pane-active-border-style "fg=#e6b99d"

set -g status "on"
set -g status-justify "left"

set -g status-style "fg=#e6b99d,bg=#101010"

set -g status-left-length "100"
set -g status-right-length "100"

set -g status-left-style NONE
set -g status-right-style NONE

# tmux popups (tmux-sessionx, fzf --tmux, etc.)
set -g popup-style "fg=#ffffff,bg=#101010"
set -g popup-border-style "fg=#e6b99d,bg=#101010"

set -g status-left "#[fg=#101010,bg=#e6b99d,bold] #S #[fg=#e6b99d,bg=#101010,nobold,nounderscore,noitalics]"
set -g status-right "#[fg=#101010,bg=#101010,nobold,nounderscore,noitalics]#[fg=#e6b99d,bg=#101010] #{prefix_highlight} #[fg=#1c1c1c,bg=#101010,nobold,nounderscore,noitalics]#[fg=#e6b99d,bg=#1c1c1c] %Y-%m-%d  %I:%M %p #[fg=#e6b99d,bg=#1c1c1c,nobold,nounderscore,noitalics]#[fg=#101010,bg=#e6b99d,bold] #h "
if-shell '[ "$(tmux show-option -gqv "clock-mode-style")" == "24" ]' {
  set -g status-right "#[fg=#101010,bg=#101010,nobold,nounderscore,noitalics]#[fg=#e6b99d,bg=#101010] #{prefix_highlight} #[fg=#1c1c1c,bg=#101010,nobold,nounderscore,noitalics]#[fg=#e6b99d,bg=#1c1c1c] %Y-%m-%d  %H:%M #[fg=#e6b99d,bg=#1c1c1c,nobold,nounderscore,noitalics]#[fg=#101010,bg=#e6b99d,bold] #h "
}

setw -g window-status-activity-style "underscore,fg=#a0a0a0,bg=#101010"
setw -g window-status-separator ""
setw -g window-status-style "NONE,fg=#a0a0a0,bg=#101010"
setw -g window-status-format "#[fg=#101010,bg=#101010,nobold,nounderscore,noitalics]#[default] #I  #W #F #[fg=#101010,bg=#101010,nobold,nounderscore,noitalics]"
setw -g window-status-current-format "#[fg=#101010,bg=#1c1c1c,nobold,nounderscore,noitalics]#[fg=#e6b99d,bg=#1c1c1c,bold] #I  #W #F #[fg=#1c1c1c,bg=#101010,nobold,nounderscore,noitalics]"

# tmux-plugins/tmux-prefix-highlight support
set -g @prefix_highlight_output_prefix "#[fg=#f5a191]#[bg=#101010]#[fg=#101010]#[bg=#f5a191]"
set -g @prefix_highlight_output_suffix ""
