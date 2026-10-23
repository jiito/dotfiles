#!/bin/sh
# Set the pane's @agent_state: "working" by default (prompt submitted, tool ran),
# or remove it with "end" when the session exits.
[ -n "$TMUX" ] || exit 0
if [ "$1" = end ]; then
  tmux set -pu -t "$TMUX_PANE" @agent_state
else
  tmux set -p -t "$TMUX_PANE" @agent_state working
fi
exit 0
