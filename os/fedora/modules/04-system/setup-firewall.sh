#!/bin/bash

# Blocks incoming connections except LocalSend. Modelled on Omarchy.

set -euo pipefail

# Pinned to release 251123. To update, read the new script, then change both.
UFW_DOCKER_COMMIT="78366b6afe6e566cd53f7e55341889c2e3c863e7"
UFW_DOCKER_SHA256="c3e5f0bf6061a3a2e7d7ac06abc80665707d2f4c91e90d76f22e4168863fb472"

if ! command -v ufw >/dev/null 2>&1; then
  echo "box: ufw not installed, skipping"
  exit 0
fi

sudo ufw default deny incoming
sudo ufw default allow outgoing

# LocalSend
sudo ufw allow 53317/tcp
sudo ufw allow 53317/udp

# Virtual machines get their address, DNS and internet through virbr0. Without
# these they boot with no network.
sudo ufw allow in on virbr0 to any port 67 proto udp
sudo ufw allow in on virbr0 to any port 53
sudo ufw route allow in on virbr0

# ufw and firewalld can't run together
if systemctl is-active --quiet firewalld; then
  sudo systemctl disable --now firewalld
  firewalld_stopped=true
else
  firewalld_stopped=false
fi

sudo ufw --force enable
sudo systemctl enable ufw

# Docker's own rules skip ufw, so a published port would be reachable from the
# network. ufw-docker blocks that.
if command -v docker >/dev/null 2>&1; then
  download=$(mktemp)
  curl -fsSL "https://raw.githubusercontent.com/chaifeng/ufw-docker/${UFW_DOCKER_COMMIT}/ufw-docker" -o "$download"
  echo "${UFW_DOCKER_SHA256}  ${download}" | sha256sum --check --quiet
  sudo install -m 755 "$download" /usr/local/bin/ufw-docker
  rm "$download"

  # Docker's range only. The default also trusts 192.168.x.x and 10.x.x.x, which
  # is most cafe wifi.
  sudo /usr/local/bin/ufw-docker install --docker-subnets 172.16.0.0/12
  sudo ufw reload

  # Stopping firewalld can drop Docker's network rules. A restart puts them back.
  if [[ $firewalld_stopped == "true" ]] && systemctl is-active --quiet docker; then
    sudo systemctl restart docker
  fi
fi

echo "✅ box: firewall blocks incoming connections, LocalSend allowed"
