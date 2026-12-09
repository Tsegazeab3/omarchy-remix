#!/usr/bin/env bash
# Fuzzy-find any tmux pane (session / window / running process / path) and jump to it.
target=$(tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index}  #{session_name} / #{window_name}  [#{pane_current_command}]  #{pane_current_path}' |
  fzf --reverse --prompt='tmux> ' \
      --preview 'tmux capture-pane -ep -t {1}' --preview-window=right:50% |
  awk '{print $1}')
[ -n "$target" ] && tmux switch-client -t "$target"
