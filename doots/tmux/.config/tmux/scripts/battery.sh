#!/bin/bash

power_supply=/sys/class/power_supply
low=25

[[ -r $power_supply/ACAD/online ]] || exit 0
[[ $(<"$power_supply/ACAD/online") == "1" ]] && exit 0

capacity=$(<"$power_supply/BAT1/capacity")

if (( capacity <= low )); then
  echo "#[bg=red,fg=black] bat ${capacity}% #[default] · "
else
  echo "bat ${capacity}% · "
fi
