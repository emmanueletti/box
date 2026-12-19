#!/bin/bash

# Records Claude's state on its tmux pane (waiting, done, working); tmux.conf rolls
# the panes of a window up into one status marker. "end" clears it on exit.
# Called from Claude Code hooks in ~/.claude/settings.json.

[[ -n $TMUX_PANE ]] || exit 0

state=$1
[[ $state == clear ]] && state=working

if [[ $state == "done" ]]; then
  # Stop also fires when the turn ends with background agents or shells still
  # running; Claude gets a new turn when they finish, and that Stop is the real done.
  running=$(jq '[.background_tasks // [] | .[] | select((.status // "running") | test("complet|fail|kill|stop|cancel") | not)] | length')
  (( running > 0 )) && state=working
elif [[ $state == waiting ]]; then
  # The idle reminder fires a minute after Claude finishes; that's "done", not a question.
  input=$(cat)
  [[ $(jq -r '.notification_type // ""' <<<"$input") == idle_prompt ]] && exit 0
  [[ $input == *"waiting for your input"* ]] && exit 0
fi

if [[ $state == end ]]; then
  tmux set -pu -t "$TMUX_PANE" @claude
else
  tmux set -p -t "$TMUX_PANE" @claude "$state"
fi

# Pane options don't trigger a status redraw; without this the marker lags up to status-interval.
tmux list-clients -F '#{client_name}' | while read -r client; do
  tmux refresh-client -S -t "$client"
done
exit 0
