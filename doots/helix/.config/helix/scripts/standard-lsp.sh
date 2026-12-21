#!/bin/sh
# Prefer the project's bundle: the global standardrb can't load bundle-only plugins.
bundle exec standardrb -v >/dev/null 2>&1 && exec bundle exec standardrb --lsp
exec standardrb --lsp
