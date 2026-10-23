#!/bin/sh
# Mark the pane's agent as waiting (@agent_state, shown red in the tmux status bar
# and choose-tree) and ring its bell (Ghostty plays the alert sound and adds 🔔 to the tab).
[ -n "$TMUX" ] || { printf '\a' > /dev/tty; exit 0; }
tmux set -p -t "$TMUX_PANE" @agent_state waiting
printf '\a' > "$(tmux display -p -t "$TMUX_PANE" '#{pane_tty}')"
