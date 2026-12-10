#!/bin/bash

set -euo pipefail

MODULE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
conf="/etc/systemd/zram-generator.conf"

if cmp -s "${MODULE_ROOT}/assets/zram-generator.conf" "$conf"; then
  echo "✅ box: zram size fix already set"
  exit 0
fi

echo "box: sizing zram to RAM with zstd"
sudo install -Dm644 "${MODULE_ROOT}/assets/zram-generator.conf" "$conf"

echo "✅ box: zram size fix set, reboot to apply"
