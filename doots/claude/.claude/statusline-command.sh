#!/usr/bin/env bash
# Claude Code status line: dir, branch (* if dirty), model, context used.

IFS=$'\t' read -r cwd model effort used < <(jq -r '[.cwd, .model.display_name // "", (.effort.level // .effort // ""), .context_window.used_percentage // ""] | @tsv')
[[ -z $effort ]] && effort=$(jq -r '.effortLevel // empty' ~/.claude/settings.json 2>/dev/null)

out=$'\033[34m'"${cwd##*/}"$'\033[0m'

if branch=$(git -C "$cwd" --no-optional-locks branch --show-current 2>/dev/null) && [[ -n $branch ]]; then
  [[ -n $(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null) ]] && branch+="*"
  out+=" $branch"
fi

[[ -n $model ]] && out+=" · $model${effort:+ ($effort)}"

if [[ -n $used ]]; then
  used=${used%.*}
  if (( used >= 90 )); then
    used=$'\033[31m'"${used}%"$'\033[0m'
  elif (( used >= 70 )); then
    used=$'\033[33m'"${used}%"$'\033[0m'
  else
    used="${used}%"
  fi
  out+=" · $used"
fi

printf '%s\n' "$out"
