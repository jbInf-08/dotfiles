#!/usr/bin/env bash
# 06-native-docker-engine.sh — a native Docker Engine inside WSL2 Ubuntu, running
# side by side with Docker Desktop.
#
# RECONSTRUCTED on 2026-12-05 from this machine's live configuration; the
# original script was lost. Every step mirrors a package, apt source or file
# that exists on the machine (versions then: docker-ce 29.7.2, containerd.io
# 2.3.3, nvidia-container-toolkit 1.20.0). It has NOT been re-run end to end,
# so read it before running it on a fresh install.
#
# Result:
#   context wsl-native -> unix:///var/run/docker-native.sock   this engine, under systemd
#   context default    -> unix:///var/run/docker.sock          Docker Desktop, while it is open
#   nvidia runtime registered; containerd image store (Engine 29's default)
# Switch with ~/bin/docker-engine (desktop | native | status | stop).
set -euo pipefail
HERE="$(cd "$(dirname "$0")/../.." && pwd)"      # the dotfiles checkout

# 1. Docker's apt repository (docs.docker.com/engine/install/ubuntu)
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 2. NVIDIA Container Toolkit, for --gpus all (needs the Windows NVIDIA driver; nothing GPU-related is installed inside WSL)
curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey \
  | sudo gpg --dearmor --yes -o /usr/share/keyrings/nvidia-container-toolkit-keyring.gpg
curl -fsSL https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list \
  | sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit-keyring.gpg] https://#g' \
  | sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list >/dev/null
sudo apt-get update
sudo apt-get install -y nvidia-container-toolkit

# 3. Configuration, copied from etc/ in this repository:
#    daemon.json            registers the nvidia runtime
#    docker.socket.d        moves the socket to docker-native.sock so it never collides with Desktop's
#    docker.service.d       dockerd takes its listener from the socket unit (-H fd://);
#                           resolver.conf makes Go honour /etc/gai.conf (GODEBUG=netdns=cgo)
sudo install -D -m 0644 "$HERE/etc/docker/daemon.json" /etc/docker/daemon.json
sudo install -D -m 0644 "$HERE/etc/systemd/system/docker.socket.d/override.conf" /etc/systemd/system/docker.socket.d/override.conf
sudo install -D -m 0644 "$HERE/etc/systemd/system/docker.service.d/override.conf" /etc/systemd/system/docker.service.d/override.conf
sudo install -D -m 0644 "$HERE/etc/systemd/system/docker.service.d/resolver.conf" /etc/systemd/system/docker.service.d/resolver.conf

# 4. Group membership; it takes effect in a new WSL session (wsl --terminate Ubuntu)
sudo usermod -aG docker "$USER"

# 5. Start it
sudo systemctl daemon-reload
sudo systemctl enable --now docker.socket docker.service

# 6. The context the client uses by default
docker context inspect wsl-native >/dev/null 2>&1 || \
  docker context create wsl-native --description "Native Docker Engine in WSL2" \
    --docker "host=unix:///var/run/docker-native.sock"
docker context use wsl-native

echo "Done. Run 'wsl --terminate Ubuntu' from Windows, reopen Ubuntu, then: docker-engine status"
