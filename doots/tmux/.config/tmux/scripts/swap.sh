#!/bin/bash

# Full swap means the kernel OOM killer is next; leave room to close things.
threshold=75

[[ -r /proc/meminfo ]] || exit 0

used=$(awk '/^SwapTotal:/ {total=$2} /^SwapFree:/ {free=$2} END {if (total) printf "%d", (total-free)*100/total; else print 0}' /proc/meminfo)
(( used <= threshold )) && exit 0

echo "#[bg=red,fg=black] swap ${used}% #[default] · "
