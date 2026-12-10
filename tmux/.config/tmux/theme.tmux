# Shared tmux UI layout.
# Colours come from the active palette in ~/.config/tmux/themes/<name>.tmux,
# which defines the @theme_* variables used below. ~/.tmux.conf sources the
# palette first, then this file. To add a theme, copy a palette file, keep the
# same variable names, and point the source-file line at it.

set -g mode-style "fg=#{@theme_fg},bg=#{@theme_surface}"

set -g message-style "fg=#{@theme_fg},bg=#{@theme_surface}"
set -g message-command-style "fg=#{@theme_fg},bg=#{@theme_surface}"

set -g pane-border-style "fg=#{@theme_border}"
set -g pane-active-border-style "fg=#{@theme_fg}"

set -g status "on"
set -g status-justify "left"

set -g status-style "fg=#{@theme_fg},bg=#{@theme_bg}"

set -g status-left-length "100"
set -g status-right-length "100"

set -g status-left-style NONE
set -g status-right-style NONE

# Popups (sesh picker, fzf --tmux, etc.)
set -g popup-style "fg=#{@theme_popup_fg},bg=#{@theme_popup_bg}"
set -g popup-border-style "fg=#{@theme_popup_border},bg=#{@theme_popup_bg}"

# Prefix indicator: hollow circle normally, filled while the prefix (Ctrl-z)
# is pressed and tmux is waiting for the next key.
set -g status-left "#[bg=#{@theme_bg}] #{?client_prefix,#[fg=#{@theme_prefix}]●,#[fg=#{@theme_muted}]○} #[fg=#{@theme_on_accent},bg=#{@theme_fg},bold] #S #[fg=#{@theme_fg},bg=#{@theme_bg},nobold,nounderscore,noitalics]"
set -g status-right "#[fg=#{@theme_surface},bg=#{@theme_bg},nobold,nounderscore,noitalics]#[fg=#{@theme_fg},bg=#{@theme_surface}] %Y-%m-%d  %I:%M %p #[fg=#{@theme_fg},bg=#{@theme_surface},nobold,nounderscore,noitalics]#[fg=#{@theme_on_accent},bg=#{@theme_fg},bold] #h "
if-shell '[ "$(tmux show-option -gqv "clock-mode-style")" == "24" ]' {
  set -g status-right "#[fg=#{@theme_surface},bg=#{@theme_bg},nobold,nounderscore,noitalics]#[fg=#{@theme_fg},bg=#{@theme_surface}] %Y-%m-%d  %H:%M #[fg=#{@theme_fg},bg=#{@theme_surface},nobold,nounderscore,noitalics]#[fg=#{@theme_on_accent},bg=#{@theme_fg},bold] #h "
}

setw -g window-status-activity-style "underscore,fg=#{@theme_muted},bg=#{@theme_bg}"
setw -g window-status-separator ""
setw -g window-status-style "NONE,fg=#{@theme_muted},bg=#{@theme_bg}"
setw -g window-status-format "#[fg=#{@theme_bg},bg=#{@theme_bg},nobold,nounderscore,noitalics]#[default] #I  #W #F #[fg=#{@theme_bg},bg=#{@theme_bg},nobold,nounderscore,noitalics]"
setw -g window-status-current-format "#[fg=#{@theme_bg},bg=#{@theme_surface},nobold,nounderscore,noitalics]#[fg=#{@theme_fg},bg=#{@theme_surface},bold] #I  #W #F #[fg=#{@theme_surface},bg=#{@theme_bg},nobold,nounderscore,noitalics]"
