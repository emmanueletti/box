#!/bin/bash

power_supply=/sys/class/power_supply

[[ -r $power_supply/ACAD/online ]] || exit 0
[[ $(<"$power_supply/ACAD/online") == "1" ]] && exit 0

echo "bat $(<"$power_supply/BAT1/capacity")% · "
