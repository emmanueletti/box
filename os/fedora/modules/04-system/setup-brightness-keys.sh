#!/bin/bash

set -euo pipefail

uuid="brightness-under-cursor@emmanueletti"

if ! command -v gnome-shell >/dev/null 2>&1; then
  echo "box: gnome-shell not installed, skipping brightness keys extension"
  exit 0
fi

# enabled-extensions is a plain gsettings array, so append rather than
# overwrite -- `gnome-extensions enable` also fails until the shell has
# rescanned, which on Wayland only happens at login.
existing="$(gsettings get org.gnome.shell enabled-extensions)"
if [[ $existing != *"'$uuid'"* ]]; then
  if [[ $existing == "@as []" ]]; then
    updated="['${uuid}']"
  else
    updated="${existing%]}, '${uuid}']"
  fi
  gsettings set org.gnome.shell enabled-extensions "$updated"
fi

echo "✅ box: brightness keys follow the pointer (active after next login)"
