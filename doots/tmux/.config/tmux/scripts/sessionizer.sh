#!/bin/bash

# Open a tmux session: create it if it doesn't exist, then switch to it (inside
# tmux) or attach to it (outside tmux).
#
#   sessionizer.sh          pick a running session or a zoxide directory in fzf
#   sessionizer.sh <dir>    open a session for that directory, named after it
#   sessionizer.sh <name>   open a session with that name, started in $PWD
#                           (used when the argument isn't an existing directory)
#
# Used by tmux's prefix f and the zsh tnew function.

if [[ -n $1 ]]; then
  pick=$1
else
  pick=$(
    {
      tmux list-sessions -F '#S' 2>/dev/null
      zoxide query -l | sed "s|^$HOME|~|"
    } | fzf --reverse --no-border --height=100% --info=inline --prompt='session> '
  ) || exit 0
fi

# An existing directory (absolute, relative or ~) becomes a session named after
# it; anything else is treated as a session name.
expanded=${pick/#\~/$HOME}
if [[ -d $expanded ]]; then
  dir=$(realpath "$expanded")
  name=$(basename "$dir")
else
  dir=$PWD
  name=$pick
fi

# tmux rejects dots and colons in session names.
name=$(tr .: __ <<<"$name")

tmux has-session -t "=$name" 2>/dev/null || tmux new-session -ds "$name" -c "$dir"

if [[ -n $TMUX ]]; then
  tmux switch-client -t "=$name"
else
  tmux attach -t "=$name"
fi
