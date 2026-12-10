#!/bin/bash

# Low available RAM warns before freezes; PSI ("some" avg10: share of the last
# 10s that tasks stalled on memory) shows a freeze in progress. Swap use alone
# isn't useful: idle pages park there and stay after RAM frees up.
warn_available=15
crit_available=10
warn_stall=10
crit_stall=25

[[ -r /proc/pressure/memory ]] || exit 0

read -r available left < <(awk '/^MemTotal:/ {total=$2} /^MemAvailable:/ {avail=$2} END {printf "%d %.1f", avail*100/total, avail/1048576}' /proc/meminfo)
read -r _ stall _ < /proc/pressure/memory
stall=${stall#avg10=}
stall=${stall%.*}

if (( available < crit_available || stall >= crit_stall )); then
  colour=red
elif (( available < warn_available || stall >= warn_stall )); then
  colour=colour208
else
  exit 0
fi

label="mem ${left}G left"
if (( stall >= crit_stall )); then
  label+=" · freezing"
elif (( stall >= warn_stall )); then
  label+=" · lagging"
fi

echo "#[bg=${colour},fg=black] ${label} #[default] · "
